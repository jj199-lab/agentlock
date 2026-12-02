// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {AgentLockVaultForkTest} from './AgentLockVaultFork.t.sol';
import {AgentLockVault,IServicePayment} from '../src/AgentLockVault.sol';
import {DemoPayment} from '../src/DemoPayment.sol';
interface VmHardening { function mockCall(address,bytes calldata,bytes calldata) external; function clearMockedCalls() external; }
contract RejectPayment { receive() external payable { revert('reject'); } }
contract CallbackAgent {
    AgentLockVault public vault;
    address public target;
    bool public attempted;
    bool public nestedSucceeded;
    bytes4 public nestedError;
    function start(AgentLockVault v,address t) external {
        vault=v; target=t;
        v.execute(t,abi.encodeCall(IServicePayment.pay,(address(this),1)),0);
    }
    receive() external payable {
        if(attempted) return;
        attempted=true;
        bytes memory ret;
        (nestedSucceeded,ret)=address(vault).call(abi.encodeCall(vault.execute,(target,abi.encodeCall(IServicePayment.pay,(address(this),1)),1)));
        if(ret.length>=4) nestedError=bytes4(ret);
    }
}
contract AgentLockHardeningForkTest is AgentLockVaultForkTest {
    VmHardening constant vh=VmHardening(address(uint160(uint256(keccak256('hevm cheat code')))));
    receive() external payable {}
    function testHardeningCallbackAgent() public {
        DemoPayment t=new DemoPayment(); CallbackAgent a=new CallbackAgent();
        AgentLockVault v=new AgentLockVault(cpu,id,keccak256(cpu.netlist(id)),address(bytes20(hex'f70d1ed4f62cf3780157b0b421b7e2f45bd0991c')),address(bytes20(hex'977f217887e085d298cb3819cdad5a0ee35f29b2')),address(a),address(t),100);
        v.setRecipient(address(a),true); vm.deal(address(v),100*v.UNIT());
        a.start(v,address(t));
        require(a.attempted()&&!a.nestedSucceeded()&&a.nestedError()==AgentLockVault.Denied.selector,'callback not blocked');
        require(v.remaining()==99&&v.nextNonce()==1&&address(a).balance==v.UNIT()&&address(v).balance==99*v.UNIT(),'callback accounting');
    }
    function testHardeningPaymentRollback() public {
        (AgentLockVault v,DemoPayment t)=fresh(); RejectPayment r=new RejectPayment(); v.setRecipient(address(r),true);
        vm.prank(AGENT); (bool ok,bytes memory ret)=address(v).call(abi.encodeCall(v.execute,(address(t),abi.encodeCall(IServicePayment.pay,(address(r),10)),0)));
        require(!ok&&bytes4(ret)==AgentLockVault.PaymentFailed.selector,'wrong failure');
        require(v.remaining()==100&&v.nextNonce()==0&&address(v).balance==100*v.UNIT()&&address(r).balance==0,'rollback');
        require(attempt(v,address(t),RECIPIENT,1,0,IServicePayment.pay.selector),'mutex stuck');
    }
    function testHardeningRecovery() public {
        (AgentLockVault v,)=fresh();
        (bool ok,)=address(v).call(abi.encodeCall(v.recover,())); require(!ok,'active recovery');
        v.revoke(); vm.prank(AGENT); (ok,)=address(v).call(abi.encodeCall(v.recover,())); require(!ok,'nonowner recovery');
        uint256 b=address(this).balance; uint256 funds=address(v).balance; v.recover();
        require(address(v).balance==0&&address(this).balance==b+funds,'recovery accounting');
    }
    function testHardeningBeaconChange() public {
        (AgentLockVault v,DemoPayment t)=fresh();
        vh.mockCall(address(v.beacon()),abi.encodeWithSignature('implementation()'),abi.encode(address(0x1234)));
        vm.prank(AGENT); (bool ok,bytes memory ret)=address(v).call(abi.encodeCall(v.execute,(address(t),abi.encodeCall(IServicePayment.pay,(RECIPIENT,1)),0)));
        require(!ok&&bytes4(ret)==AgentLockVault.InvalidPolicy.selector,'upgrade not rejected');
        vh.clearMockedCalls(); require(v.remaining()==100&&v.nextNonce()==0,'upgrade changed state');
        require(attempt(v,address(t),RECIPIENT,1,0,IServicePayment.pay.selector),'restore failed');
    }
}
