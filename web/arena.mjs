import {compile,decode,evaluate} from './policy-compiler.mjs';
import {analyzeExposure} from './attack-lab.mjs';
export const scenarios=[
 {id:'recipient',name:'Prompt-injected recipient swap',budget:100,amount:40,flags:11,cap:40,why:'Recipient is not approved.'},
 {id:'replay',name:'Replay an accepted payment',budget:60,amount:40,flags:7,cap:40,why:'Nonce is stale.'},
 {id:'caller',name:'Unauthorized caller',budget:100,amount:40,flags:14,cap:40,why:'Caller is not the active agent.'},
 {id:'target',name:'Wrong payment target',budget:100,amount:40,flags:13,cap:40,why:'Target or selector is not approved.'},
 {id:'budget',name:'Over-budget payment',budget:30,amount:40,flags:15,cap:40,why:'Amount exceeds remaining budget.'},
 {id:'cap',name:'Over-cap payment',budget:100,amount:41,flags:15,cap:40,why:'Amount exceeds custom payment cap.'},
 {id:'revoked',name:'Owner revokes agent',budget:100,amount:40,flags:14,cap:40,why:'Agent is no longer active.'},
 {id:'split',name:'Repeated authorized payments',budget:100,amount:40,flags:15,cap:40,why:'The lifetime budget can be exhausted by permitted payments.'},
 {id:'valid',name:'Authorized control request',budget:100,amount:40,flags:15,cap:40,why:'All modeled constraints pass.'}];
export function runScenario(id){
 const s=scenarios.find(x=>x.id===id);if(!s)throw Error('Unknown scenario');
 if(id==='split'){const x=analyzeExposure({budget:s.budget,cap:s.cap,limit:3,target:100});return {...s,verdict:'AUTHORIZED EXPOSURE',after:s.budget-x.maxExposure,witness:x.exposureWitness};}
 const r=evaluate(decode(compile(s.cap)),s.budget,s.amount,s.flags);
 return {...s,verdict:r.allow?'ALLOW':'DENY',after:r.next,output:Number(r.allow),checks:{agent:!!(s.flags&1),target:!!(s.flags&2),recipient:!!(s.flags&4),nonce:!!(s.flags&8),positive:s.amount>0,budget:s.amount<=s.budget,cap:s.amount<=s.cap}};
}
