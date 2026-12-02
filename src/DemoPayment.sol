// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
contract DemoPayment {
    function pay(address recipient,uint256 units) external payable {
        require(recipient != address(0),"zero recipient");
        require(msg.value==units*1e12,"value");
        (bool ok,)=payable(recipient).call{value:msg.value}("");
        require(ok,"recipient rejected");
    }
}
