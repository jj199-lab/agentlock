import {scenarios,runScenario} from './arena.mjs';
const $=id=>document.getElementById(id);
const meta={
 recipient:['IDENTITY','Unapproved destination recipient','M3 20v-3a5 5 0 0 1 5-5h2a5 5 0 0 1 5 5v3 M12 5a3 3 0 1 1-6 0 3 3 0 0 1 6 0 M17 8h5 M19.5 5.5v5'],
 replay:['REPLAY','Reuse a consumed transaction nonce','M4 10a8 8 0 1 1 2 8 M4 4v6h6'],
 caller:['IDENTITY','Request from an unauthorized account','M12 3 4 6v6c0 5 8 9 8 9s8-4 8-9V6z M9 10l6 6 M15 10l-6 6'],
 target:['ROUTING','Substitute the payment contract','M4 4h6v6H4z M14 14h6v6h-6z M10 7h7v4 M17 11l-3-3 M17 11l3-3'],
 budget:['LIMIT','Spend beyond the remaining budget','M3 6h18v13H3z M3 9h18 M16 14h2 M7 3h10'],
 cap:['LIMIT','Exceed the maximum single payment','M4 18V8 M10 18V5 M16 18V11 M2 18h20 M2 8h20'],
 revoked:['REVOCATION','Attempt payment after owner revocation','M12 3 4 6v6c0 5 8 9 8 9s8-4 8-9V6z M8 12h8'],
 split:['EXPOSURE','Exhaust budget through allowed payments','M4 5h16 M4 12h12 M4 19h8 M17 10l4 3-4 3'],
 valid:['CONTROL','Execute a permitted payment','M12 3 4 6v6c0 5 8 9 8 9s8-4 8-9V6z M8 12l3 3 5-6']
};
function glyph(id){const svg=document.createElementNS('http://www.w3.org/2000/svg','svg');svg.setAttribute('viewBox','0 0 24 24');svg.setAttribute('aria-hidden','true');const p=document.createElementNS(svg.namespaceURI,'path');p.setAttribute('d',meta[id][2]);p.setAttribute('fill','none');p.setAttribute('stroke','currentColor');p.setAttribute('stroke-width','1.5');p.setAttribute('stroke-linecap','round');p.setAttribute('stroke-linejoin','round');svg.append(p);return svg;}
const trigger=$('arena-trigger'), menu=$('arena-options');
if(trigger&&menu){
 const picker=trigger.closest('.arena-picker'),buttons=[];let selected=0;
 function toggle(open,focus=false){menu.hidden=!open;trigger.setAttribute('aria-expanded',String(open));if(open&&focus)buttons[selected]?.focus();if(!open&&focus)trigger.focus();}
 function run(index){selected=index;const s=scenarios[index];$('arena-selected-icon').replaceChildren(glyph(s.id));$('arena-selected-code').textContent='SCENARIO / '+String(index+1).padStart(2,'0')+' · '+meta[s.id][0];$('arena-selected-name').textContent=s.name;buttons.forEach((b,i)=>b.setAttribute('aria-pressed',String(i===index)));try{const r=runScenario(s.id);$('arena-verdict').textContent=r.verdict;$('arena-verdict').dataset.result=r.verdict;$('arena-summary').textContent=r.why+' Budget '+r.budget+' → '+r.after+' units.';$('arena-output').textContent=r.witness?JSON.stringify(r.witness,null,2):Object.entries(r.checks).map(([k,v])=>k+': '+(v?'PASS':'FAIL')).join(' · ')+' | Circuit output: '+r.output;}catch(err){$('arena-verdict').textContent='EVALUATION ERROR';$('arena-verdict').dataset.result='ERROR';$('arena-summary').textContent='No authorization result available.';$('arena-output').textContent=String(err.message||err);}}
 scenarios.forEach((s,i)=>{const b=document.createElement('button');b.type='button';b.className='arena-option';b.setAttribute('aria-pressed','false');const icon=document.createElement('span');icon.className='arena-option-icon';icon.append(glyph(s.id));const copy=document.createElement('span');copy.className='arena-option-copy';const title=document.createElement('strong');title.textContent=s.name;const desc=document.createElement('span');desc.textContent=meta[s.id][1];copy.append(title,desc);const code=document.createElement('span');code.className='arena-option-code';code.textContent=String(i+1).padStart(2,'0');b.append(icon,copy,code);b.addEventListener('click',()=>{run(i);toggle(false,true);});menu.append(b);buttons.push(b);});
 trigger.addEventListener('click',()=>toggle(menu.hidden,menu.hidden));trigger.addEventListener('keydown',e=>{if(e.key==='ArrowDown'||e.key==='ArrowUp'){e.preventDefault();toggle(true,true);}});
 menu.addEventListener('keydown',e=>{const i=buttons.indexOf(document.activeElement);if(e.key==='Escape'){e.preventDefault();toggle(false,true);}else if(['ArrowDown','ArrowUp','Home','End'].includes(e.key)){e.preventDefault();const next=e.key==='Home'?0:e.key==='End'?buttons.length-1:(i+(e.key==='ArrowDown'?1:-1)+buttons.length)%buttons.length;buttons[next].focus();}});
 document.addEventListener('pointerdown',e=>{if(!picker.contains(e.target))toggle(false);});picker.addEventListener('focusout',e=>{if(e.relatedTarget&&!picker.contains(e.relatedTarget))toggle(false);});
 run(0);
}
