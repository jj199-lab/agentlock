// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {ITapeOut} from './ITapeOut.sol';
import {IServicePayment,IBeaconView} from './AgentLockVault.sol';

/// @notice Bounded native-payment demonstration; not a general-purpose wallet.
contract ConfigurableAgentLockVault {
    error Denied(); error InvalidPolicy(); error PaymentFailed();
    address public immutable owner;
    address public immutable agent;
    ITapeOut public immutable processor;
    uint256 public immutable circuitId;
    uint32 public immutable policyGateCount;
    uint8 public immutable paymentCap;
    bytes32 public immutable processorHash;
    address public immutable target;
    bytes32 public immutable targetHash;
    bytes32 public immutable netlistHash;
    IBeaconView public immutable beacon;
    address public immutable implementation;
    bytes32 public immutable implementationHash;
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
    constructor(ITapeOut p,uint256 id,bytes32 expectedHash,address b,address impl,address a,address t,uint8 budget,uint8 cap,uint32 expectedGates) {
        if(a==address(0)||b==address(0)||impl==address(0)||t==address(0)||t.code.length==0||address(p).code.length==0||impl.code.length==0||budget==0||cap==0||expectedGates==0||a==msg.sender) revert InvalidPolicy();
        owner=msg.sender; agent=a; processor=p; policyGateCount=expectedGates; paymentCap=cap; processorHash=address(p).codehash; circuitId=id; target=t; targetHash=t.codehash;
        beacon=IBeaconView(b); implementation=impl; implementationHash=impl.codehash; netlistHash=expectedHash; remaining=budget;
        (uint32 ni,uint32 no,uint32 ns,uint32 gates)=p.circuitInfo(id);
        if(ni!=12||no!=1||ns!=8||gates!=expectedGates||keccak256(p.netlist(id))!=expectedHash||beacon.implementation()!=impl) revert InvalidPolicy();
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
        if(address(processor).codehash!=processorHash||beacon.implementation()!=implementation||implementation.codehash!=implementationHash||keccak256(processor.netlist(circuitId))!=netlistHash) revert InvalidPolicy();
        uint8 flags=0;
        if(msg.sender==agent&&active) flags|=1;
        if(destination==target&&destination.codehash==targetHash&&selector==IServicePayment.pay.selector) flags|=2;
        if(approvedRecipient[recipient]) flags|=4;
        if(nonce==nextNonce) flags|=8;
        (bytes memory state,bytes memory result)=processor.step(circuitId,abi.encodePacked(remaining),abi.encodePacked(uint8(amount),flags));
        if(state.length!=1||result.length!=1) revert InvalidPolicy();
        if(uint8(result[0])!=1) revert Denied();
        // Defense in depth: never accept an unsafe transition even if the evaluator is compromised.
        if(flags!=15||amount==0||amount>remaining||amount>paymentCap||uint8(state[0])!=remaining-amount) revert InvalidPolicy();
        entered=true; remaining=uint8(state[0]); nextNonce=nonce+1;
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
