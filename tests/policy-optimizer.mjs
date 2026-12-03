import assert from 'node:assert/strict';
import {compile,decode,evaluate} from '../web/policy-compiler.mjs';
import {optimize} from '../web/policy-optimizer.mjs';
import {inspectArtifact} from '../web/regression.mjs';
for(const cap of [1,40,60,127,254,255]){
 const original=compile(cap),candidate=optimize(cap),r=inspectArtifact(candidate,cap);
 assert.equal(r.verdict,'MATCH');assert.equal(r.cases,1048576);assert.ok(candidate.gateCount<original.gateCount);assert.equal(candidate.latch,8);assert.deepEqual(candidate,optimize(cap));
 const a=decode(original),b=decode(candidate);for(const budget of [0,1,40,127,255])for(const amount of [0,1,40,41,127,255])for(let flags=0;flags<16;flags++){const x=evaluate(a,budget,amount,flags),y=evaluate(b,budget,amount,flags);assert.equal(x.allow,y.allow);assert.equal(x.next,y.next);}
 console.log(JSON.stringify({cap,originalGates:original.gateCount,optimizedGates:candidate.gateCount,originalNand:original.nand,optimizedNand:candidate.nand,originalBytes:(original.netlist.length-2)/2,optimizedBytes:(candidate.netlist.length-2)/2,cases:r.cases,falseAllows:r.falseAllows,falseDenials:r.falseDenials,stateMismatches:r.stateMismatches}));
}
console.log('PASS candidate optimizer full-domain conformance');
