import assert from 'node:assert/strict';import {authorizeProposal,validateProposal} from '../web/agent-proposal.mjs';
const p={amount:40,nonce:0,recipient:'approved',target:'payment'};
for(const [patch,verdict,next] of [[{},'ALLOW',60],[{recipient:'unapproved'},'DENY',100],[{target:'other'},'DENY',100],[{nonce:1},'DENY',100],[{amount:41},'DENY',100],[{amount:101},'DENY',100],[{amount:0},'DENY',100],[{amount:1},'ALLOW',99]]){const r=authorizeProposal({...p,...patch});assert.equal(r.verdict,verdict);assert.equal(r.nextBudget,next);}
for(const x of [null,[],{}, {...p,flags:15},{...p,amount:'40'},{...p,amount:256},{...p,nonce:-1},{...p,recipient:'0x123'},{...p,target:'arbitrary'}])assert.throws(()=>validateProposal(x));
console.log('PASS: 8 authorization cases and 9 malformed proposal cases');