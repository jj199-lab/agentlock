// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {IServicePayment} from '../src/AgentLockVault.sol';

/// @notice Bounded native-payment demonstration; not a general-purpose wallet.
contract SolidityPolicyBaseline {
    error Denied(); error InvalidPolicy(); error PaymentFailed();
    address public immutable owner;
    address public immutable agent;
    address public immutable target;
    bytes32 public immutable targetHash;
    uint256 public constant UNIT = 1e12; // 0.000001 OKB per unit
    uint8 public remaining;
    uint256 public nextNonce;
    bool public active = true;
    bool private entered;
    mapping(address => bool) public approvedRecipient;
    event Executed(uint256 indexed nonce,address indexed recipient,uint8 amount,uint8 remainingBudget);
    event Revoked();
    event Recovered(uint256 amount);
    event RecipientSet(address indexed recipient,bool allowed);
    constructor(address a,address t,uint8 budget) {
        if(a==address(0)||t==address(0)||t.code.length==0||budget==0) revert InvalidPolicy();
        owner=msg.sender; agent=a; target=t; targetHash=t.codehash; remaining=budget;
    }
    receive() external payable {}
    function setRecipient(address r,bool allowed) external {
        if(msg.sender!=owner||r==address(0)) revert Denied();
        approvedRecipient[r]=allowed; emit RecipientSet(r,allowed);
    }
    function revoke() external { if(msg.sender!=owner) revert Denied(); active=false; emit Revoked(); }
    function execute(address destination,bytes calldata data,uint256 nonce) external {
        if(entered||data.length!=68) revert Denied();
        bytes4 selector=bytes4(data[:4]);
        (address recipient,uint256 amount)=abi.decode(data[4:],(address,uint256));
        if(amount>255||recipient==address(0)||recipient==address(this)) revert Denied();
        uint8 flags=0;
        if(msg.sender==agent&&active) flags|=1;
        if(destination==target&&destination.codehash==targetHash&&selector==IServicePayment.pay.selector) flags|=2;
        if(approvedRecipient[recipient]) flags|=4;
        if(nonce==nextNonce) flags|=8;
        if(flags!=15||amount==0||amount>remaining) revert Denied();
        entered=true; remaining=remaining-uint8(amount); nextNonce=nonce+1;
        (bool ok,)=destination.call{value:amount*UNIT}(abi.encodeCall(IServicePayment.pay,(recipient,amount)));
        if(!ok) revert PaymentFailed();
        entered=false; emit Executed(nonce,recipient,uint8(amount),remaining);
    }
    function recover() external {
        if(msg.sender!=owner||active||entered) revert Denied();
        uint256 balance=address(this).balance;
        entered=true; (bool ok,)=payable(owner).call{value:balance}("");
        if(!ok) revert PaymentFailed(); entered=false; emit Recovered(balance);
    }
}
