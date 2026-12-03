import {scenarios,runScenario} from './arena.mjs';
const $=id=>document.getElementById(id);
const select=$('arena-select');if(select){for(const s of scenarios){const o=document.createElement('option');o.value=s.id;o.textContent=s.name;select.append(o);}
function run(){const r=runScenario(select.value);$('arena-verdict').textContent=r.verdict;$('arena-verdict').dataset.result=r.verdict;$('arena-summary').textContent=r.why+' Budget '+r.budget+' → '+r.after+' units.';$('arena-output').textContent=r.witness?JSON.stringify(r.witness,null,2):Object.entries(r.checks).map(([k,v])=>k+': '+(v?'PASS':'FAIL')).join(' · ')+' | Circuit output: '+r.output;}
select.addEventListener('change',run);run();}
