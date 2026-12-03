import {compile,decode,evaluate} from './policy-compiler.mjs';
// Search the finite budget graph. Valid host flags and fresh nonce assumed for every successful payment.
export function analyzeExposure({budget,cap,limit,target=budget}){
 if(![budget,cap,limit,target].every(Number.isInteger)||budget<0||budget>255||cap<1||cap>255||limit<0||limit>255||target<0||target>255)throw Error('Budget, target and limit: 0–255; cap: 1–255');
 const p=compile(cap),r=decode(p),dist=Array(256).fill(Infinity),prev=Array(256).fill(null),queue=[budget];dist[budget]=0;let checked=0,edges=0;
 for(let head=0;head<queue.length;head++){const b=queue[head];for(let a=0;a<256;a++){
  const x=evaluate(r,b,a,15);checked++;
  const expected=a>0&&a<=b&&a<=cap;
  if(x.allow!==expected||x.next!==(expected?b-a:b))throw Error('Circuit/host invariant mismatch at '+b+','+a);
  if(!x.allow)continue;edges++;
  if(!Number.isFinite(dist[x.next])){dist[x.next]=dist[b]+1;prev[x.next]={before:b,amount:a,after:x.next};queue.push(x.next);}
 }}
 function witness(end){if(end===null)return null;const steps=[];let b=end;while(b!==budget){const e=prev[b];if(!e)throw Error('Missing predecessor');steps.push(e);b=e.before;}steps.reverse();let state=budget;
 for(const e of steps){const x=evaluate(r,state,e.amount,15);if(!x.allow||e.before!==state||e.after!==x.next)throw Error('Witness replay failed');state=x.next;}return steps;}
 const reachable=queue.filter(b=>dist[b]<=limit),end=Math.min(...reachable);
 const targetStates=queue.filter(b=>budget-b>=target).sort((a,b)=>dist[a]-dist[b]||b-a);
 const hit=targetStates.length?targetStates[0]:null;
 const frontier=[];for(let k=0;k<=Math.min(limit,Math.max(...queue.map(b=>dist[b])));k++){frontier.push({transactions:k,exposure:budget-Math.min(...queue.filter(b=>dist[b]<=k))});}
 return {schema:'agentlock.exposure.v1',budget,cap,limit,target,gateCount:p.gateCount,reachableStates:queue.length,checkedTransitions:checked,allowedEdges:edges,maxExposure:budget-end,exposureWitness:witness(end),minimumTransactionsToTarget:hit===null?null:dist[hit],targetReachableWithinLimit:hit!==null&&dist[hit]<=limit,targetWitness:witness(hit),minimumTransactionsToExhaust:Number.isFinite(dist[0])?dist[0]:null,frontier,assumptions:['All four host flags valid on every accepted request','Fresh nonce, funded vault and successful payment adapter','Fixed budget; no replenishment, fees, owner changes or external contract behavior modeled']};
}
