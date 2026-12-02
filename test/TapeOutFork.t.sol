// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {ITapeOut, ITapeOutFactory} from "../src/ITapeOut.sol";
interface Vm {
    function deal(address, uint256) external;
    function prank(address) external;
}

interface IERC20Fee {
    function transfer(address to, uint256 amount)
        external returns (bool);

    function approve(address spender, uint256 amount)
        external returns (bool);

    function balanceOf(address account)
        external view returns (uint256);

    function allowance(address owner, address spender)
        external view returns (uint256);
}
interface Materials {
    function mint(uint256 id, uint256 amount) external;
    function mintPrice() external view returns(uint256);
    function protocolFee() external view returns(uint256);
    function balanceOf(address, uint256) external view returns(uint256);
}
contract TapeOutForkTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    ITapeOutFactory constant factory = ITapeOutFactory(address(bytes20(hex"1f09daefa827f02cbb40967cc91b259763760761")));
    ITapeOut cpu;
    uint256 id;
    event log_named_uint(string key, uint256 val);
    event log_named_address(string key, address val);
    function setUp() public {
        require(block.chainid == 196, "wrong chain");
        vm.deal(address(this), 10 ether);
        uint256 fee = factory.deployFee();

        IERC20Fee bem = IERC20Fee(
            address(bytes20(hex"60e62efa9405d6873c5deabd4e6cc91c25363952"))
        );

        address treasury = address(bytes20(
            hex"571d447f4f24688ec35ccf07f1d6993655f6af15"
        ));

        uint256 funding = 100000000;

        require(
            bem.balanceOf(treasury) >= funding,
            "Insufficient fork treasury balance"
        );

        vm.prank(treasury);
        require(
            bem.transfer(address(this), funding),
            "Fork BEM funding failed"
        );

        require(
            bem.balanceOf(address(this)) >= fee,
            "Insufficient test BEM"
        );

        require(
            bem.approve(address(factory), fee),
            "Factory approval failed"
        );

        require(
            bem.allowance(address(this), address(factory)) == fee,
            "Factory allowance mismatch"
        );

        emit log_named_uint(
            "BEM deployment fee base units", fee
        );
        (address t, address c) = factory.createCPU("AgentLock Fork", "ALF", "Local only", 10000, 0);
        require(factory.isCPU(c), "not registered");
        cpu = ITapeOut(c);
        Materials m = Materials(t);
        uint256 price = m.mintPrice();
        uint256 flat = m.protocolFee();
        uint256 nandCost = 205 * price + flat;
        uint256 latchCost = 8 * price + flat;
        uint256 totalCost = nandCost + latchCost;

        uint256 balanceBefore = bem.balanceOf(address(this));

        require(
            balanceBefore >= totalCost,
            "Insufficient BEM for minting"
        );

        require(
            bem.approve(t, totalCost),
            "Transistor approval failed"
        );

        require(
            bem.allowance(address(this), t) == totalCost,
            "Transistor allowance mismatch"
        );

        m.mint(0, 205);
        m.mint(1, 8);

        require(
            balanceBefore - bem.balanceOf(address(this))
                == totalCost,
            "Unexpected BEM mint expenditure"
        );

        emit log_named_address("transistor contract", t);
        emit log_named_uint("NAND mint cost BEM", nandCost);
        emit log_named_uint("LATCH mint cost BEM", latchCost);
        emit log_named_uint("Total mint cost BEM", totalCost);

        require(m.balanceOf(address(this),0)==205 && m.balanceOf(address(this),1)==8,"mint mismatch");
        bytes memory nl = hex"010000c4010000c8010000cc010000d0010000d4010000d8010000dc010000e00000000e0000020000000e0000160000000200001600000017000018000000190000000000001900001a0000000000001a0000001b00001c0000000e00000e0000001e0000020000001f00001f0000001900001900000021000000000000220000220000002000002000000023000023000000240000250000000f0000030000000f00002700000003000027000000280000290000002a0000260000002a00002b0000002600002b0000002c00002d0000000f00000f0000002f000003000000300000300000002a00002a00000032000026000000330000330000003100003100000034000034000000350000360000001000000400000010000038000000040000380000003900003a0000003b0000370000003b00003c0000003700003c0000003d00003e0000001000001000000040000004000000410000410000003b00003b00000043000037000000440000440000004200004200000045000045000000460000470000001100000500000011000049000000050000490000004a00004b0000004c0000480000004c00004d0000004800004d0000004e00004f0000001100001100000051000005000000520000520000004c00004c0000005400004800000055000055000000530000530000005600005600000057000058000000120000060000001200005a0000000600005a0000005b00005c0000005d0000590000005d00005e0000005900005e0000005f0000600000001200001200000062000006000000630000630000005d00005d0000006500005900000066000066000000640000640000006700006700000068000069000000130000070000001300006b0000000700006b0000006c00006d0000006e00006a0000006e00006f0000006a00006f000000700000710000001300001300000073000007000000740000740000006e00006e0000007600006a0000007700007700000075000075000000780000780000007900007a000000140000080000001400007c0000000800007c0000007d00007e0000007f00007b0000007f0000800000007b000080000000810000820000001400001400000084000008000000850000850000007f00007f0000008700007b0000008800008800000086000086000000890000890000008a00008b000000150000090000001500008d0000000900008d0000008e00008f0000009000008c000000900000910000008c00009100000092000093000000150000150000009500000900000096000096000000900000900000009800008c00000099000099000000970000970000009a00009a0000009b00009c0000009d00009d0000009e00000a0000009f00009f000000a000000b000000a10000a1000000a200000c000000a30000a3000000a400000d000000a50000a50000000000000000000002000002000000a70000a8000000a90000a900000003000003000000aa0000ab000000ac0000ac00000004000004000000ad0000ae000000af0000af00000005000005000000b00000b1000000b20000b200000006000006000000b30000b4000000b50000b500000007000007000000b60000b7000000b80000b800000008000008000000b90000ba000000bb0000bb00000009000009000000bc0000bd000000a60000be000000bf0000bf000000c000001d000000c00000c0000000c200000e000000c10000c3000000c000002e000000c00000c0000000c600000f000000c50000c7000000c000003f000000c00000c0000000ca000010000000c90000cb000000c0000050000000c00000c0000000ce000011000000cd0000cf000000c0000061000000c00000c0000000d2000012000000d10000d3000000c0000072000000c00000c0000000d6000013000000d50000d7000000c0000083000000c00000c0000000da000014000000d90000db000000c0000094000000c00000c0000000de000015000000dd0000df000000c00000c0000000e10000e1";
        uint256 tapeFee = cpu.TAPEOUT_FEE();
        id = cpu.tapeout{value:tapeFee}(nl,12,1);
        (uint32 ni,uint32 no,uint32 ns,uint32 gates)=cpu.circuitInfo(id);
        require(ni==12 && no==1 && ns==8 && gates==213,"metadata mismatch");
        require(keccak256(cpu.netlist(id))==keccak256(nl),"netlist mismatch");
        require(m.balanceOf(address(this),0)==0 && m.balanceOf(address(this),1)==0,"burn mismatch");
        emit log_named_address("fork processor",c);
        emit log_named_uint("factory fee BEM base units",fee);
        emit log_named_uint("mint flat fee BEM base units",flat);
        emit log_named_uint("mint price BEM base units",price);
        emit log_named_uint("tapeout fee wei",tapeFee);
        emit log_named_uint("circuit id",id);
    }
    function check(uint8 budget,uint8 amount,uint8 flags) internal view returns(uint8) {
        (bytes memory next,bytes memory out)=cpu.step(id,abi.encodePacked(budget),abi.encodePacked(amount,flags));
        bool allow=flags==15 && amount>0 && amount<=budget;
        require(next.length==1 && out.length==1,"length mismatch");
        require(uint8(out[0])==(allow?1:0),"decision mismatch");
        require(uint8(next[0])==(allow?budget-amount:budget),"state mismatch");
        return uint8(next[0]);
    }
    function testBoundaryAndFlags() public view {
        for(uint8 f=0;f<16;f++){check(100,40,f);}
        check(0,0,15);check(0,1,15);check(255,255,15);check(255,0,15);check(127,128,15);check(128,127,15);
    }
    function testSequential() public view {
        uint8 b=check(100,40,15);b=check(b,70,15);b=check(b,10,14);b=check(b,60,15);b=check(b,1,15);require(b==0,"final budget");
    }
    function testEvaluationGas() public {
        uint256 beforeGas=gasleft();check(100,40,15);emit log_named_uint("step plus checks gas",beforeGas-gasleft());
    }
    function onERC1155Received(address,address,uint256,uint256,bytes calldata) external pure returns(bytes4){return 0xf23a6e61;}
    function onERC721Received(address,address,uint256,bytes calldata) external pure returns(bytes4){return 0x150b7a02;}
    function supportsInterface(bytes4 x) external pure returns(bool){return x==0x01ffc9a7 || x==0x4e2312e0;}
    function onERC1155BatchReceived(address,address,uint256[] calldata,uint256[] calldata,bytes calldata) external pure returns(bytes4){return 0xbc197c81;}
}
