import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
for(const [args,status] of [[['40','60'],3],[['40','60','--allow-expansion'],0],[['60','40'],0],[['40','40'],0],[['0','40'],64]]){
 const p=spawnSync(process.execPath,['scripts/policy-release.mjs',...args],{encoding:'utf8'});
 assert.equal(p.status,status,p.stderr||p.stdout);if(status!==64){const r=JSON.parse(p.stdout);assert.equal(r.cases,1048576);assert.equal(r.oracleMismatches+r.stateMismatches,0);}
 console.log('PASS release gate',args.join(' '),'exit',status);
}
