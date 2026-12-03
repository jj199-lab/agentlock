import assert from 'node:assert/strict';
import {comparePolicies,checkBatch} from '../web/policy-diff.mjs';
for(const cap of [1,40,60,255])for(const budget of [0,1,40,60,127,255])for(const base of [0,32,96,224])for(const flags of [0,7,14,15])checkBatch(cap,budget,base,flags);
for(const [a,b,verdict] of [[40,60,'PERMISSION_EXPANSION'],[60,40,'STRICTER'],[40,40,'EQUIVALENT']]){
 const r=comparePolicies(a,b);assert.equal(r.cases,1048576);assert.equal(r.oracleMismatches,0);assert.equal(r.stateMismatches,0);assert.equal(r.verdict,verdict);
 let expected=0;for(let x=Math.min(a,b)+1;x<=Math.max(a,b);x++)expected+=256-x;
 assert.equal(r.newlyAllowed,b>a?expected:0);assert.equal(r.newlyDenied,b<a?expected:0);assert.equal(r.unchanged+r.newlyAllowed+r.newlyDenied,r.cases);
 if(b>a)assert.equal(r.firstExpansion.amount,a+1);if(b<a)assert.equal(r.firstRestriction.amount,b+1);
 console.log(JSON.stringify(r));
}
console.log('PASS full-domain policy release gate');
