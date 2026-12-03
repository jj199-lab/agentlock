import {compile,decode} from './policy-compiler.mjs';
// Candidate optimizer for our own generated TAP-02 layout. Preserve state order,
// constant/input signal numbering and final NAND as the sole output.
export function optimize(cap=255){
 const p=compile(cap),src=decode(p),r=Array.from({length:8},()=>[1,0]);
 const map=Array.from({length:22},(_,i)=>i),cache=new Map();
 function nand(a,b){
  if(a===0||b===0)return 1;
  if(a===1&&b===1)return 0;
  if(a===1)a=b;if(b===1)b=a;
  if(a===b&&a>=22){const x=r[a-14];if(x[0]===0&&x[1]===x[2])return x[1];}
  const lo=Math.min(a,b),hi=Math.max(a,b),key=lo+','+hi;
  if(cache.has(key))return cache.get(key);
  const id=14+r.length;r.push([0,lo,hi]);cache.set(key,id);return id;
 }
 for(let i=8;i<src.length;i++){const [op,a,b]=src[i];if(op!==0)throw Error('Unexpected gate layout');map[14+i]=nand(map[a],map[b]);}
 const state=src.slice(0,8).map(x=>map[x[1]]),out=map[13+src.length];
 // Mark combinational dependencies of output and all latch inputs.
 const live=new Set();function mark(id){if(id<22||live.has(id))return;live.add(id);const x=r[id-14];mark(x[1]);mark(x[2]);}
 state.forEach(mark);mark(out);
 const dst=Array.from({length:8},()=>[1,0]),remap=Array.from({length:22},(_,i)=>i);
 for(let i=8;i<r.length;i++){const id=14+i;if(!live.has(id))continue;remap[id]=14+dst.length;dst.push([0,remap[r[i][1]],remap[r[i][2]]]);}
 for(let i=0;i<8;i++)dst[i][1]=remap[state[i]];
 // Explicit double inversion ensures output is the last gate even if shared.
 const o=remap[out],n=14+dst.length;dst.push([0,o,o],[0,n,n]);
 const netlist='0x'+dst.map(([op,...args])=>op.toString(16).padStart(2,'0')+args.map(a=>a.toString(16).padStart(6,'0')).join('')).join('');
 return {...p,gateCount:dst.length,nand:dst.length-8,netlist};
}
