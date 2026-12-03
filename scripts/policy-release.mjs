import {comparePolicies} from '../web/policy-diff.mjs';
const [a,b,...opts]=process.argv.slice(2);
if(!/^[0-9]+$/.test(a??'')||!/^[0-9]+$/.test(b??'')||opts.some(x=>x!=='--allow-expansion')){console.error('Usage: node scripts/policy-release.mjs OLD_CAP NEW_CAP [--allow-expansion]');process.exit(64);}
try{
 const r=comparePolicies(Number(a),Number(b));console.log(JSON.stringify(r,null,2));
 if(r.oracleMismatches||r.stateMismatches)process.exitCode=2;
 else if(r.newlyAllowed&&!opts.includes('--allow-expansion'))process.exitCode=3;
}catch(e){console.error(e.message);process.exitCode=64;}
