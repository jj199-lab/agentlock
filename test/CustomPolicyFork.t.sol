// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {ITapeOut,ITapeOutFactory} from "../src/ITapeOut.sol";
import {ConfigurableAgentLockVault} from "../src/ConfigurableAgentLockVault.sol";
import {IServicePayment,IBeaconView} from "../src/AgentLockVault.sol";
import {DemoPayment} from "../src/DemoPayment.sol";
import {IERC20Fee,Materials} from "./TapeOutFork.t.sol";
import {Cap40Fixture} from "./Cap40Fixture.sol";
interface CustomVm {
    function deal(address,uint256) external;
    function prank(address) external;
    function expectRevert(bytes4) external;
    function load(address,bytes32) external view returns(bytes32);
}
contract CustomPolicyForkTest {
    CustomVm constant vm=CustomVm(address(uint160(uint256(keccak256("hevm cheat code")))));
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
        (address t,address c)=factory.createCPU("AgentLock Cap40","AL40","Fork only",10000,0);
        require(factory.isCPU(c),"registry");
        require(address(uint160(uint256(vm.load(c,bytes32(uint256(keccak256("eip1967.proxy.beacon"))-1)))))==beacon,"processor beacon");
        cpu=ITapeOut(c);
        Materials m=Materials(t);
        uint256 cost=(Cap40Fixture.NAND+Cap40Fixture.LATCH)*m.mintPrice()+2*m.protocolFee();
        require(bem.approve(t,cost),"mint approval");
        m.mint(0,Cap40Fixture.NAND);m.mint(1,Cap40Fixture.LATCH);
        require(m.balanceOf(address(this),0)==Cap40Fixture.NAND&&m.balanceOf(address(this),1)==Cap40Fixture.LATCH,"mint");
        bytes memory nl=Cap40Fixture.netlist();
        id=cpu.tapeout{value:cpu.TAPEOUT_FEE()}(nl,12,1);
        require(m.balanceOf(address(this),0)==0&&m.balanceOf(address(this),1)==0,"burn");
        require(keccak256(cpu.netlist(id))==keccak256(nl),"registered bytes");
        target=new DemoPayment();
        capped=new ConfigurableAgentLockVault(cpu,id,keccak256(nl),beacon,impl,AGENT,address(target),100,40,Cap40Fixture.GATES);
        uncapped=new ConfigurableAgentLockVault(baseline,1,BASE_HASH,beacon,impl,AGENT,address(target),100,255,213);
        capped.setRecipient(RECIPIENT,true);uncapped.setRecipient(RECIPIENT,true);
        vm.deal(address(capped),100e12);vm.deal(address(uncapped),100e12);
        require(AGENT.code.length==0&&RECIPIENT.code.length==0,"test EOAs");
        emit log_named_uint("custom gate count",Cap40Fixture.GATES);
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
    function testPolicyDifferentiation() public {
        direct(cpu,id,100,41,15,false);direct(baseline,1,100,41,15,true);
        uint256 beforeBalance=RECIPIENT.balance;
        deny(capped,41,0);assertState(capped,100,0);
        pay(uncapped,41,0);assertState(uncapped,59,1);
        pay(capped,40,0);assertState(capped,60,1);
        require(RECIPIENT.balance==beforeBalance+81e12,"recipient credit");
    }
    function testCumulativeSequence() public {
        pay(capped,40,0);deny(capped,41,1);deny(capped,10,0);
        pay(capped,40,1);deny(capped,21,2);pay(capped,20,2);deny(capped,1,3);
        assertState(capped,0,3);
    }
    function testDirectCircuitFlagsAndBoundaries() public view {
        for(uint8 f=0;f<16;f++)direct(cpu,id,100,40,f,f==15);
        direct(cpu,id,255,255,15,false);direct(cpu,id,0,1,15,false);
        direct(cpu,id,40,40,15,true);direct(cpu,id,39,40,15,false);direct(cpu,id,100,0,15,false);
    }
    function testManifestMismatch() public {
        vm.expectRevert(ConfigurableAgentLockVault.InvalidPolicy.selector);
        new ConfigurableAgentLockVault(cpu,id,bytes32(0),beacon,impl,AGENT,address(target),100,40,Cap40Fixture.GATES);
        vm.expectRevert(ConfigurableAgentLockVault.InvalidPolicy.selector);
        new ConfigurableAgentLockVault(cpu,id,keccak256(Cap40Fixture.netlist()),beacon,impl,AGENT,address(target),100,40,213);
    }
    function testHostCapDefense() public {
        // Intentionally inconsistent manifest: baseline circuit allows 41; host cap independently rejects.
        ConfigurableAgentLockVault v=new ConfigurableAgentLockVault(baseline,1,BASE_HASH,beacon,impl,AGENT,address(target),100,40,213);
        v.setRecipient(RECIPIENT,true);vm.deal(address(v),100e12);
        vm.expectRevert(ConfigurableAgentLockVault.InvalidPolicy.selector);
        vm.prank(AGENT);v.execute(address(target),data(41),0);
        assertState(v,100,0);
    }
    function onERC1155Received(address,address,uint256,uint256,bytes calldata) external pure returns(bytes4){return 0xf23a6e61;}
    function onERC1155BatchReceived(address,address,uint256[] calldata,uint256[] calldata,bytes calldata) external pure returns(bytes4){return 0xbc197c81;}
    function onERC721Received(address,address,uint256,bytes calldata) external pure returns(bytes4){return 0x150b7a02;}
    function supportsInterface(bytes4 x) external pure returns(bool){return x==0x01ffc9a7||x==0x4e2312e0;}
}
