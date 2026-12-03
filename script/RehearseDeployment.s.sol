// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {ITapeOut, ITapeOutFactory} from "../src/ITapeOut.sol";
import {AgentLockVault,IServicePayment,IBeaconView} from "../src/AgentLockVault.sol";
import {DemoPayment} from "../src/DemoPayment.sol";
import {IERC20Fee,Materials} from "../test/TapeOutFork.t.sol";

interface RehearsalVm {
    function envAddress(string calldata) external view returns(address);
    function startBroadcast(address) external;
    function stopBroadcast() external;
    function load(address,bytes32) external view returns(bytes32);
}

contract RehearseDeployment {
    RehearsalVm constant vm = RehearsalVm(address(uint160(uint256(keccak256("hevm cheat code")))));
    ITapeOutFactory constant factory = ITapeOutFactory(address(bytes20(hex"1f09daefa827f02cbb40967cc91b259763760761")));
    IERC20Fee constant bem = IERC20Fee(address(bytes20(hex"60e62efa9405d6873c5deabd4e6cc91c25363952")));
    address constant beacon = address(bytes20(hex"f70d1ed4f62cf3780157b0b421b7e2f45bd0991c"));
    address constant implementation = address(bytes20(hex"977f217887e085d298cb3819cdad5a0ee35f29b2"));
    bytes32 constant IMPL_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
    bytes32 constant BEACON_SLOT = bytes32(uint256(keccak256("eip1967.proxy.beacon"))-1);
    uint256 constant FUNDING = 100 * 1e12;
    event log_named_uint(string key,uint256 val);
    event log_named_address(string key,address val);
    event log_named_bytes32(string key,bytes32 val);
    function run() external {
        address owner=vm.envAddress("DEPLOY_OWNER");
        address agent=vm.envAddress("DEPLOY_AGENT");
        address recipient=vm.envAddress("DEPLOY_RECIPIENT");
        require(block.chainid==196,"wrong chain");
        require(owner!=address(0)&&agent!=address(0)&&recipient!=address(0)&&owner!=agent&&agent!=recipient,"invalid roles");
        require(owner.code.length==0&&agent.code.length==0&&recipient.code.length==0,"EOAs only");
        require(address(uint160(uint256(vm.load(address(factory),IMPL_SLOT))))==address(bytes20(hex"336e9f0f4c3fee7c8c803377e4dea00293f4ae2a")),"factory changed");
        require(IBeaconView(beacon).implementation()==implementation,"implementation changed");
        uint256 fee=factory.deployFee();
        require(fee==10000000&&factory.protocolFee()==1000000,"factory fee changed");
        uint256 initialBEM=bem.balanceOf(owner);
        require(initialBEM>=12000000&&owner.balance>=1300000000000000+FUNDING,"insufficient funds");
        require(bem.allowance(owner,address(factory))==0,"existing factory allowance");
        bytes memory nl=hex"010000c4010000c8010000cc010000d0010000d4010000d8010000dc010000e00000000e0000020000000e0000160000000200001600000017000018000000190000000000001900001a0000000000001a0000001b00001c0000000e00000e0000001e0000020000001f00001f0000001900001900000021000000000000220000220000002000002000000023000023000000240000250000000f0000030000000f00002700000003000027000000280000290000002a0000260000002a00002b0000002600002b0000002c00002d0000000f00000f0000002f000003000000300000300000002a00002a00000032000026000000330000330000003100003100000034000034000000350000360000001000000400000010000038000000040000380000003900003a0000003b0000370000003b00003c0000003700003c0000003d00003e0000001000001000000040000004000000410000410000003b00003b00000043000037000000440000440000004200004200000045000045000000460000470000001100000500000011000049000000050000490000004a00004b0000004c0000480000004c00004d0000004800004d0000004e00004f0000001100001100000051000005000000520000520000004c00004c0000005400004800000055000055000000530000530000005600005600000057000058000000120000060000001200005a0000000600005a0000005b00005c0000005d0000590000005d00005e0000005900005e0000005f0000600000001200001200000062000006000000630000630000005d00005d0000006500005900000066000066000000640000640000006700006700000068000069000000130000070000001300006b0000000700006b0000006c00006d0000006e00006a0000006e00006f0000006a00006f000000700000710000001300001300000073000007000000740000740000006e00006e0000007600006a0000007700007700000075000075000000780000780000007900007a000000140000080000001400007c0000000800007c0000007d00007e0000007f00007b0000007f0000800000007b000080000000810000820000001400001400000084000008000000850000850000007f00007f0000008700007b0000008800008800000086000086000000890000890000008a00008b000000150000090000001500008d0000000900008d0000008e00008f0000009000008c000000900000910000008c00009100000092000093000000150000150000009500000900000096000096000000900000900000009800008c00000099000099000000970000970000009a00009a0000009b00009c0000009d00009d0000009e00000a0000009f00009f000000a000000b000000a10000a1000000a200000c000000a30000a3000000a400000d000000a50000a50000000000000000000002000002000000a70000a8000000a90000a900000003000003000000aa0000ab000000ac0000ac00000004000004000000ad0000ae000000af0000af00000005000005000000b00000b1000000b20000b200000006000006000000b30000b4000000b50000b500000007000007000000b60000b7000000b80000b800000008000008000000b90000ba000000bb0000bb00000009000009000000bc0000bd000000a60000be000000bf0000bf000000c000001d000000c00000c0000000c200000e000000c10000c3000000c000002e000000c00000c0000000c600000f000000c50000c7000000c000003f000000c00000c0000000ca000010000000c90000cb000000c0000050000000c00000c0000000ce000011000000cd0000cf000000c0000061000000c00000c0000000d2000012000000d10000d3000000c0000072000000c00000c0000000d6000013000000d50000d7000000c0000083000000c00000c0000000da000014000000d90000db000000c0000094000000c00000c0000000de000015000000dd0000df000000c00000c0000000e10000e1";
        vm.startBroadcast(owner);
        require(bem.approve(address(factory),fee),"approve factory");
        (address t,address c)=factory.createCPU("AgentLock","ALOCK","Deterministic agent payment policy",10000,0);
        require(factory.isCPU(c),"unregistered CPU");
        require(address(uint160(uint256(vm.load(c,BEACON_SLOT))))==beacon,"unexpected processor beacon");
        require(IBeaconView(beacon).implementation()==implementation,"implementation changed");
        Materials m=Materials(t);
        require(m.mintPrice()==0&&m.protocolFee()==1000000,"mint fee changed");
        require(bem.approve(t,2000000),"approve mint");
        m.mint(0,205);
        m.mint(1,8);
        require(m.balanceOf(owner,0)==205&&m.balanceOf(owner,1)==8,"mint mismatch");
        ITapeOut cpu=ITapeOut(c);
        require(cpu.TAPEOUT_FEE()==1300000000000000,"tapeout fee changed");
        uint256 id=cpu.tapeout{value:1300000000000000}(nl,12,1);
        require(keccak256(cpu.netlist(id))==keccak256(nl),"netlist mismatch");
        require(m.balanceOf(owner,0)==0&&m.balanceOf(owner,1)==0,"burn mismatch");
        require(initialBEM-bem.balanceOf(owner)==12000000,"BEM expenditure mismatch");
        require(bem.allowance(owner,address(factory))==0&&bem.allowance(owner,t)==0,"residual allowance");
        DemoPayment target=new DemoPayment();
        AgentLockVault vault=new AgentLockVault(cpu,id,keccak256(nl),beacon,implementation,agent,address(target),100);
        vault.setRecipient(recipient,true);
        (bool funded,)=address(vault).call{value:FUNDING}("");
        require(funded,"fund failed");
        vm.stopBroadcast();
        require(vault.owner()==owner&&vault.agent()==agent&&vault.approvedRecipient(recipient)&&vault.remaining()==100&&vault.nextNonce()==0&&vault.active()&&address(vault).balance==FUNDING,"vault mismatch");
        (bytes memory next,bytes memory output)=cpu.step(id,hex"64",hex"280f");
        require(keccak256(next)==keccak256(hex"3c")&&keccak256(output)==keccak256(hex"01"),"allow mismatch");
        (next,output)=cpu.step(id,hex"3c",hex"460f");
        require(keccak256(next)==keccak256(hex"3c")&&keccak256(output)==keccak256(hex"00"),"deny mismatch");
        emit log_named_address("SIMULATED transistor",t);
        emit log_named_address("SIMULATED processor",c);
        emit log_named_uint("SIMULATED circuit id",id);
        emit log_named_address("SIMULATED payment target",address(target));
        emit log_named_address("SIMULATED vault",address(vault));
        emit log_named_bytes32("netlist hash",keccak256(nl));
        emit log_named_uint("BEM spent (base units)",initialBEM-bem.balanceOf(owner));
        emit log_named_uint("native value committed (wei, excluding gas)",1300000000000000+FUNDING);
    }
}
