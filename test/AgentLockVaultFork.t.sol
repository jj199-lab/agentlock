// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {TapeOutForkTest} from './TapeOutFork.t.sol';
import {AgentLockVault,IServicePayment} from '../src/AgentLockVault.sol';
import {DemoPayment} from '../src/DemoPayment.sol';
contract AgentLockVaultForkTest is TapeOutForkTest {
    address constant AGENT=address(0xA11CE);
    address constant RECIPIENT=address(0xBEEF);
    address constant OTHER=address(0xCAFE);
    function fresh() internal returns(AgentLockVault v,DemoPayment t) {
        t=new DemoPayment();
        v=new AgentLockVault(cpu,id,keccak256(cpu.netlist(id)),address(bytes20(hex'f70d1ed4f62cf3780157b0b421b7e2f45bd0991c')),address(bytes20(hex'977f217887e085d298cb3819cdad5a0ee35f29b2')),AGENT,address(t),100);
        v.setRecipient(RECIPIENT,true); vm.deal(address(v),100*v.UNIT());
    }
    function attempt(AgentLockVault v,address dest,address r,uint256 amount,uint256 nonce,bytes4 selector) internal returns(bool ok) {
        vm.prank(AGENT); (ok,)=address(v).call(abi.encodeCall(v.execute,(dest,abi.encodeWithSelector(selector,r,amount),nonce)));
    }
    function testVaultSequence() public {
        (AgentLockVault v,DemoPayment t)=fresh(); uint256 beforeBalance=RECIPIENT.balance;
        require(attempt(v,address(t),RECIPIENT,40,0,IServicePayment.pay.selector),'valid payment');
        require(v.remaining()==60&&v.nextNonce()==1&&RECIPIENT.balance==beforeBalance+40*v.UNIT(),'state or payment');
        require(!attempt(v,address(t),RECIPIENT,70,1,IServicePayment.pay.selector),'overspend');
        require(!attempt(v,address(t),OTHER,10,1,IServicePayment.pay.selector),'recipient');
        require(!attempt(v,OTHER,RECIPIENT,10,1,IServicePayment.pay.selector),'target');
        require(!attempt(v,address(t),RECIPIENT,10,1,bytes4(0x095ea7b3)),'selector');
        require(!attempt(v,address(t),RECIPIENT,10,0,IServicePayment.pay.selector),'replay');
        require(!attempt(v,address(t),RECIPIENT,256,1,IServicePayment.pay.selector),'truncation');
        require(!attempt(v,address(t),RECIPIENT,0,1,IServicePayment.pay.selector),'zero');
        require(v.remaining()==60&&v.nextNonce()==1&&RECIPIENT.balance==beforeBalance+40*v.UNIT(),'denial changed state');
        require(attempt(v,address(t),RECIPIENT,60,1,IServicePayment.pay.selector),'final valid payment');
        require(v.remaining()==0&&v.nextNonce()==2&&address(v).balance==0,'final state');
    }
    function testVaultRevocationAndCaller() public {
        (AgentLockVault v,DemoPayment t)=fresh();
        (bool ok,)=address(v).call(abi.encodeCall(v.execute,(address(t),abi.encodeCall(IServicePayment.pay,(RECIPIENT,1)),0)));
        require(!ok,'unauthorized caller'); v.revoke();
        require(!attempt(v,address(t),RECIPIENT,1,0,IServicePayment.pay.selector),'revoked agent');
        require(v.remaining()==100&&v.nextNonce()==0,'denial changed state');
    }
}
