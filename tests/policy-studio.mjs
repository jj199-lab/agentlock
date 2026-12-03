import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {compile,decode,evaluate,verify} from '../web/policy-compiler.mjs';
const baseline=JSON.parse(readFileSync(new URL('../circuits/policy.json',import.meta.url),'utf8'));
assert.equal(compile(255).netlist,baseline.netlist);
assert.equal(compile(255).gateCount,213);
for(const cap of [1,40,127,254,255]){const p=compile(cap);assert.equal(p.netlist,compile(cap).netlist);console.log('PASS cap',cap,verify(p),'cases');}
const r=decode(compile(40));assert.equal(evaluate(r,60,41,15).allow,false);assert.equal(evaluate(r,60,40,15).next,20);
console.log('PASS baseline byte equality and configurable cap');
