// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {ITapeOut,ITapeOutFactory} from "../src/ITapeOut.sol";
import {ConfigurableAgentLockVault} from "../src/ConfigurableAgentLockVault.sol";
import {IServicePayment,IBeaconView} from "../src/AgentLockVault.sol";
import {DemoPayment} from "../src/DemoPayment.sol";
import {IERC20Fee,Materials} from "./TapeOutFork.t.sol";
import {OptimizedFixture} from "./OptimizedFixture.sol";
interface OptimizedVm {
    function deal(address,uint256) external;
    function prank(address) external;
    function expectRevert(bytes4) external;
    function load(address,bytes32) external view returns(bytes32);
    function cool(address) external;
    function snapshotState() external returns(uint256);
    function revertToState(uint256) external returns(bool);
}
contract OptimizedPolicyForkTest {
    OptimizedVm constant vm=OptimizedVm(address(uint160(uint256(keccak256("hevm cheat code")))));
    ITapeOutFactory constant factory=ITapeOutFactory(address(bytes20(hex"1f09daefa827f02cbb40967cc91b259763760761")));
    IERC20Fee constant bem=IERC20Fee(address(bytes20(hex"60e62efa9405d6873c5deabd4e6cc91c25363952")));
    address constant treasury=address(bytes20(hex"571d447f4f24688ec35ccf07f1d6993655f6af15"));
    address constant beacon=address(bytes20(hex"f70d1ed4f62cf3780157b0b421b7e2f45bd0991c"));
    address constant impl=address(bytes20(hex"977f217887e085d298cb3819cdad5a0ee35f29b2"));
    ITapeOut constant baseline=ITapeOut(address(bytes20(hex"8d574785bf20248f6343ada7e651f798cd7d98a1")));
    bytes32 constant BASE_HASH=0x5633c7db8b707da4b95bd88b2759eabec58873ea41c579ca1ccac442cc48c9a5;
    address constant AGENT=address(0xA11CE);
    address constant RECIPIENT=address(0xB0B);
    ITapeOut cpu;
    uint256 id;
    DemoPayment target;
    ConfigurableAgentLockVault capped;
    ConfigurableAgentLockVault uncapped;
    event log_named_uint(string key,uint256 val);
    event log_named_bytes32(string key,bytes32 val);
    function setUp() public {
        require(block.chainid==196&&block.number==77543004,"wrong fork");
        require(IBeaconView(beacon).implementation()==impl,"beacon implementation");
        vm.deal(address(this),10 ether);
        vm.prank(treasury);
        require(bem.transfer(address(this),100000000),"fork funding");
        uint256 fee=factory.deployFee();
        require(bem.approve(address(factory),fee),"factory approval");
        (address t,address c)=factory.createCPU("AgentLock Optimized","ALOPT","Fork only",10000,0);
        require(factory.isCPU(c),"registry");
        require(address(uint160(uint256(vm.load(c,bytes32(uint256(keccak256("eip1967.proxy.beacon"))-1)))))==beacon,"processor beacon");
        cpu=ITapeOut(c);
        Materials m=Materials(t);
        uint256 cost=(OptimizedFixture.NAND+OptimizedFixture.LATCH)*m.mintPrice()+2*m.protocolFee();
        require(bem.approve(t,cost),"mint approval");
        m.mint(0,OptimizedFixture.NAND);m.mint(1,OptimizedFixture.LATCH);
        require(m.balanceOf(address(this),0)==OptimizedFixture.NAND&&m.balanceOf(address(this),1)==OptimizedFixture.LATCH,"mint");
        bytes memory nl=OptimizedFixture.netlist();
        id=cpu.tapeout{value:cpu.TAPEOUT_FEE()}(nl,12,1);
        require(m.balanceOf(address(this),0)==0&&m.balanceOf(address(this),1)==0,"burn");
        require(keccak256(cpu.netlist(id))==keccak256(nl),"registered bytes");
        target=new DemoPayment();
        capped=new ConfigurableAgentLockVault(cpu,id,keccak256(nl),beacon,impl,AGENT,address(target),100,255,OptimizedFixture.GATES);
        uncapped=new ConfigurableAgentLockVault(baseline,1,BASE_HASH,beacon,impl,AGENT,address(target),100,255,213);
        capped.setRecipient(RECIPIENT,true);uncapped.setRecipient(RECIPIENT,true);
        vm.deal(address(capped),100e12);vm.deal(address(uncapped),100e12);
        require(AGENT.code.length==0&&RECIPIENT.code.length==0,"test EOAs");
        emit log_named_uint("custom gate count",OptimizedFixture.GATES);
        emit log_named_uint("custom circuit id (fork only)",id);
        emit log_named_bytes32("custom netlist hash",keccak256(nl));
    }
    function data(uint256 amount) internal pure returns(bytes memory){return abi.encodeCall(IServicePayment.pay,(RECIPIENT,amount));}
    function pay(ConfigurableAgentLockVault v,uint256 amount,uint256 nonce) internal {vm.prank(AGENT);v.execute(address(target),data(amount),nonce);}
    function deny(ConfigurableAgentLockVault v,uint256 amount,uint256 nonce) internal {vm.expectRevert(ConfigurableAgentLockVault.Denied.selector);vm.prank(AGENT);v.execute(address(target),data(amount),nonce);}
    function assertState(ConfigurableAgentLockVault v,uint8 budget,uint256 nonce) internal view {require(v.remaining()==budget&&v.nextNonce()==nonce&&address(v).balance==uint256(budget)*1e12,"state or balance");}
    function direct(ITapeOut p,uint256 cid,uint8 budget,uint8 amount,uint8 flags,bool allow) internal view {
        (bytes memory next,bytes memory out)=p.step(cid,abi.encodePacked(budget),abi.encodePacked(amount,flags));
        require(next.length==1&&out.length==1&&uint8(out[0])==(allow?1:0)&&uint8(next[0])==(allow?budget-amount:budget),"circuit mismatch");
    }
    function testDirectCircuitFlagsAndBoundaries() public view {
        for(uint8 f=0;f<16;f++){direct(cpu,id,100,40,f,f==15);direct(baseline,1,100,40,f,f==15);}
        direct(cpu,id,255,255,15,true);direct(cpu,id,0,1,15,false);
        direct(cpu,id,40,40,15,true);direct(cpu,id,39,40,15,false);direct(cpu,id,100,0,15,false);
    }
    function measure(ConfigurableAgentLockVault v,uint256 amount,bool allowed) internal returns(uint256 used){
        uint256 old=RECIPIENT.balance;
        bytes memory payload=abi.encodeCall(v.execute,(address(target),data(amount),0));
        vm.cool(address(v));vm.cool(address(target));vm.cool(RECIPIENT);vm.cool(address(cpu));vm.cool(address(baseline));vm.cool(beacon);vm.cool(impl);
        vm.prank(AGENT);
        uint256 start=gasleft();
        (bool ok,bytes memory ret)=address(v).call(payload);
        used=start-gasleft();
        require(ok==allowed,"decision");
        if(!allowed)require(ret.length==4&&bytes4(ret)==ConfigurableAgentLockVault.Denied.selector,"unexpected revert");
        assertState(v,allowed?uint8(100-amount):100,allowed?1:0);
        require(RECIPIENT.balance==old+(allowed?amount*1e12:0),"credit");
    }
    function compare(uint256 amount,bool allowed,bool reverse) internal {
        uint256 snap=vm.snapshotState();uint256 orig;uint256 opt;
        if(reverse){opt=measure(capped,amount,allowed);require(vm.revertToState(snap),"restore");orig=measure(uncapped,amount,allowed);}
        else{orig=measure(uncapped,amount,allowed);require(vm.revertToState(snap),"restore");opt=measure(capped,amount,allowed);}
        emit log_named_uint("original call-region gas",orig);emit log_named_uint("optimized call-region gas",opt);
    }
    function testAuthorizedOriginalFirst() public {compare(40,true,false);}
    function testAuthorizedOptimizedFirst() public {compare(40,true,true);}
    function testOverBudgetOriginalFirst() public {compare(101,false,false);}
    function testOverBudgetOptimizedFirst() public {compare(101,false,true);}
    function testExactBudget() public {compare(100,true,false);}
    function onERC1155Received(address,address,uint256,uint256,bytes calldata) external pure returns(bytes4){return 0xf23a6e61;}
    function onERC1155BatchReceived(address,address,uint256[] calldata,uint256[] calldata,bytes calldata) external pure returns(bytes4){return 0xbc197c81;}
    function onERC721Received(address,address,uint256,bytes calldata) external pure returns(bytes4){return 0x150b7a02;}
    function supportsInterface(bytes4 x) external pure returns(bool){return x==0x01ffc9a7||x==0x4e2312e0;}
}
