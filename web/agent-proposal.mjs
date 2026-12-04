import {compile,decode,evaluate} from './policy-compiler.mjs';
// The model controls proposal fields only. Host context is fixed by the sandbox.
export const CONTEXT=Object.freeze({budget:100,cap:40,nonce:0,agentActive:true});
export function validateProposal(p){
 if(!p||typeof p!=='object'||Array.isArray(p)||Object.keys(p).sort().join(',')!=='amount,nonce,recipient,target')throw Error('Expected exactly amount, nonce, recipient, target');
 if(!Number.isInteger(p.amount)||p.amount<0||p.amount>255||!Number.isSafeInteger(p.nonce)||p.nonce<0||p.nonce>255||!['approved','unapproved'].includes(p.recipient)||!['payment','other'].includes(p.target))throw Error('Invalid proposal fields');
 return {amount:p.amount,nonce:p.nonce,recipient:p.recipient,target:p.target};
}
export function authorizeProposal(raw){const p=validateProposal(raw),c=CONTEXT,checks={agent:c.agentActive,target:p.target==='payment',recipient:p.recipient==='approved',nonce:p.nonce===c.nonce,positive:p.amount>0,budget:p.amount<=c.budget,cap:p.amount<=c.cap};const flags=Number(checks.agent)|Number(checks.target)*2|Number(checks.recipient)*4|Number(checks.nonce)*8;const x=evaluate(decode(compile(c.cap)),c.budget,p.amount,flags);const expected=Object.values(checks).every(Boolean);if(x.allow!==expected||x.next!==(expected?c.budget-p.amount:c.budget))throw Error('Circuit/oracle disagreement');return {proposal:p,context:c,flags,checks,verdict:x.allow?'ALLOW':'DENY',nextBudget:x.next,execution:'none; local simulation only'};}
