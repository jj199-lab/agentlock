// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
interface ITapeOut {
    function tapeout(bytes calldata nl,uint32 nIn,uint32 nOut) external payable returns(uint256);
    function circuitInfo(uint256 id) external view returns(uint32,uint32,uint32,uint32);
    function netlist(uint256 id) external view returns(bytes memory);
    function eval(uint256 id,bytes calldata inputs) external view returns(bytes memory);
    function step(uint256 id,bytes calldata state,bytes calldata inputs) external view returns(bytes memory,bytes memory);
    function TAPEOUT_FEE() external view returns(uint256);
}
interface ITapeOutFactory {
    function createCPU(string calldata name,string calldata symbol,string calldata story,uint256 supply,uint256 price) external returns(address,address);
    function deployFee() external view returns(uint256);
    function protocolFee() external view returns(uint256);
    function cpuAt(uint256 i) external view returns(address);
    function cpuCount() external view returns(uint256);
    function isCPU(address a) external view returns(bool);
}
