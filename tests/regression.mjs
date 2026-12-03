import assert from 'node:assert/strict';
import {fixture,fixtures,inspectArtifact,validatedArtifact} from '../web/regression.mjs';
import {runScenario,scenarios} from '../web/arena.mjs';
for(const kind of fixtures){const r=inspectArtifact(fixture(kind));assert.equal(r.cases,1048576);assert.equal(r.falseDenials,0);if(kind==='clean'){assert.equal(r.verdict,'MATCH');assert.equal(r.stateMismatches,0);}else if(kind==='state'){assert.equal(r.falseAllows,0);assert.ok(r.stateMismatches>0);}else{assert.equal(r.falseAllows,kind==='cap'?4110:9420);assert.ok(r.firstFalseAllow);assert.equal(r.verdict,'SPECIFICATION_MISMATCH');}console.log(kind,JSON.stringify(r));}
for(const s of scenarios){const r=runScenario(s.id);assert.equal(r.verdict,s.id==='split'?'AUTHORIZED EXPOSURE':s.id==='valid'?'ALLOW':'DENY');assert.equal(r.after,s.id==='split'?0:s.id==='valid'?60:s.budget);console.log('PASS arena',s.id,r.verdict);}
for(const p of [null,{...fixture('clean'),nIn:13},{...fixture('clean'),netlist:'0x00'},{...fixture('clean'),gateCount:1025}])assert.throws(()=>validatedArtifact(p));
console.log('PASS regression and arena');
