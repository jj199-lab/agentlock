// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {AgentLockVault,IServicePayment} from "../src/AgentLockVault.sol";
import {ITapeOut} from "../src/ITapeOut.sol";
import {DemoPayment} from "../src/DemoPayment.sol";
import {SolidityPolicyBaseline} from "./SolidityPolicyBaseline.sol";

interface BenchmarkVm {
    function deal(address,uint256) external;
    function prank(address) external;
    function snapshotState() external returns(uint256);
    function revertToState(uint256) external returns(bool);
    function cool(address) external;
}
interface BenchVault {
    function execute(address,bytes calldata,uint256) external;
    function setRecipient(address,bool) external;
    function revoke() external;
    function remaining() external view returns(uint8);
    function nextNonce() external view returns(uint256);
}
contract PolicyGasBenchmarkTest {
    BenchmarkVm constant vm=BenchmarkVm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address constant P=address(bytes20(hex"8d574785bf20248f6343ada7e651f798cd7d98a1"));
    address constant B=address(bytes20(hex"f70d1ed4f62cf3780157b0b421b7e2f45bd0991c"));
    address constant I=address(bytes20(hex"977f217887e085d298cb3819cDAD5A0ee35F29B2"));
    bytes32 constant H=0x5633c7db8b707da4b95bd88b2759eabec58873ea41c579ca1ccac442cc48c9a5;
    address constant AGENT=address(0xA11CE);
    address constant RECIPIENT=address(0xB0B);
    address constant OTHER=address(0xDEAD);
    BenchVault tape;
    BenchVault direct;
    DemoPayment paymentTarget;
    event log_named_uint(string key,uint256 val);
    event log_named_string(string key,string val);
    function setUp() public {
        require(block.chainid==196 && block.number==77543004,"pin X Layer benchmark block");
        paymentTarget=new DemoPayment();
        tape=BenchVault(address(new AgentLockVault(ITapeOut(P),1,H,B,I,AGENT,address(paymentTarget),100)));
        direct=BenchVault(address(new SolidityPolicyBaseline(AGENT,address(paymentTarget),100)));
        tape.setRecipient(RECIPIENT,true); direct.setRecipient(RECIPIENT,true);
        vm.deal(address(tape),100e12);vm.deal(address(direct),100e12);
        vm.deal(RECIPIENT,1 ether);
        require(AGENT.code.length==0&&RECIPIENT.code.length==0&&OTHER.code.length==0,"benchmark EOAs");
    }
    function measure(BenchVault v,address caller,address target,address recipient,uint256 amount,uint256 nonce,bool allowed,uint8 expectedBudget,uint256 expectedNonce) internal returns(uint256 used) {
        uint256 oldRecipient=RECIPIENT.balance;
        uint256 oldVault=address(v).balance;
        bytes memory data=abi.encodeCall(BenchVault.execute,(target,abi.encodeCall(IServicePayment.pay,(recipient,amount)),nonce));
        // Reset account warmth; storage warmth is controlled by separate test functions
        // and the state snapshot. Report call-region gas, not a mined transaction fee.
        vm.cool(address(v));vm.cool(address(paymentTarget));vm.cool(RECIPIENT);vm.cool(P);vm.cool(B);vm.cool(I);
        vm.prank(caller);
        uint256 start=gasleft();
        (bool ok,bytes memory out)=address(v).call(data);
        used=start-gasleft();
        require(ok==allowed,"decision mismatch");
        if(!allowed)require(out.length==4&&bytes4(out)==bytes4(keccak256("Denied()")),"unexpected error");
        require(v.remaining()==expectedBudget&&v.nextNonce()==expectedNonce,"state mismatch");
        uint256 debit=allowed?amount*1e12:0;
        require(address(v).balance==oldVault-debit&&RECIPIENT.balance==oldRecipient+debit,"balance mismatch");
    }
    function compare(string memory label,address caller,address target,address recipient,uint256 amount,uint256 nonce,bool allowed,uint8 expectedBudget,uint256 expectedNonce) internal {
        uint256 snap=vm.snapshotState();
        uint256 tg=measure(tape,caller,target,recipient,amount,nonce,allowed,expectedBudget,expectedNonce);
        require(vm.revertToState(snap),"snapshot restore");
        uint256 sg=measure(direct,caller,target,recipient,amount,nonce,allowed,expectedBudget,expectedNonce);
        emit log_named_string("scenario",label);
        emit log_named_uint("TapeOut call-region gas",tg);
        emit log_named_uint("Solidity call-region gas",sg);
        emit log_named_uint("extra gas (TapeOut)",tg>sg?tg-sg:0);
    }
    function testAuthorized() public {compare("authorized 40",AGENT,address(paymentTarget),RECIPIENT,40,0,true,60,1);}
    function testOverBudget() public {compare("over budget 101",AGENT,address(paymentTarget),RECIPIENT,101,0,false,100,0);}
    function testRecipient() public {compare("unapproved recipient",AGENT,address(paymentTarget),OTHER,10,0,false,100,0);}
    function testTarget() public {compare("wrong target",AGENT,OTHER,RECIPIENT,10,0,false,100,0);}
    function testNonce() public {compare("future nonce",AGENT,address(paymentTarget),RECIPIENT,10,1,false,100,0);}
    function testCaller() public {compare("unauthorized caller",OTHER,address(paymentTarget),RECIPIENT,10,0,false,100,0);}
    function testZero() public {compare("zero amount",AGENT,address(paymentTarget),RECIPIENT,0,0,false,100,0);}
    function testExactBudget() public {compare("exact budget 100",AGENT,address(paymentTarget),RECIPIENT,100,0,true,0,1);}
    function testRevoked() public {tape.revoke();direct.revoke();compare("revoked agent",AGENT,address(paymentTarget),RECIPIENT,10,0,false,100,0);}
}
