import {optimize} from '../web/policy-optimizer.mjs';
import {writeFileSync,readFileSync} from 'node:fs';
const p=optimize(255);if(p.gateCount!==164||p.nand!==156||p.latch!==8)throw Error('Unexpected candidate dimensions');
const path=new URL('../test/OptimizedFixture.sol',import.meta.url);
const source='// SPDX-License-Identifier: MIT\npragma solidity ^0.8.24;\nlibrary OptimizedFixture {\n    uint32 internal constant GATES = '+p.gateCount+';\n    uint256 internal constant NAND = '+p.nand+';\n    uint256 internal constant LATCH = '+p.latch+';\n    function netlist() internal pure returns(bytes memory) { return hex"'+p.netlist.slice(2)+'"; }\n}\n';
if(process.argv.includes('--check')){if(readFileSync(path,'utf8')!==source)throw Error('Stale optimized fixture');}else writeFileSync(path,source);
console.log('Optimized fixture:',p.gateCount,'elements;',p.nand,'NAND;',p.latch,'LATCH');
