import {compile,decode,evaluate} from './policy-compiler.mjs';
// 32 independent cases per machine word. Bit k represents amount base+k.
// Evaluate the serialized circuit, including all next-state latch outputs.
const patterns=Array.from({length:5},(_,i)=>{let v=0;for(let k=0;k<32;k++)if((k>>i)&1)v|=1<<k;return v>>>0});
export function batch(records,budget,base,flags){
 const s=new Uint32Array(14+records.length),l=[];
 s[1]=0xffffffff;
 for(let i=0;i<8;i++)s[2+i]=i<5?patterns[i]:((base>>i)&1)?0xffffffff:0;
 for(let i=0;i<4;i++)s[10+i]=((flags>>i)&1)?0xffffffff:0;
 for(let i=0;i<records.length;i++){const [op,a,b]=records[i];if(op===0)s[14+i]=~(s[a]&s[b]);else{s[14+i]=((budget>>l.length)&1)?0xffffffff:0;l.push(a);}}
 return {allow:s[s.length-1],next:l.map(a=>s[a])};
}
export function unpack(x,k){return {allow:!!((x.allow>>>k)&1),next:x.next.reduce((v,w,i)=>v|(((w>>>k)&1)<<i),0)}}
export function comparePolicies(oldCap,newCap){
 const a=compile(oldCap),b=compile(newCap),ar=decode(a),br=decode(b);
 const report={schema:'agentlock.policy-diff.v1',oldCap,newCap,oldGates:a.gateCount,newGates:b.gateCount,cases:0,newlyAllowed:0,newlyDenied:0,unchanged:0,oracleMismatches:0,stateMismatches:0,firstExpansion:null,firstRestriction:null,firstMismatch:null};
 for(let budget=0;budget<256;budget++)for(let flags=0;flags<16;flags++)for(let base=0;base<256;base+=32){
  const x=batch(ar,budget,base,flags),y=batch(br,budget,base,flags);
  for(let k=0;k<32;k++){const amount=base+k,old=unpack(x,k),next=unpack(y,k),o=flags===15&&amount>0&&amount<=budget&&amount<=oldCap,n=flags===15&&amount>0&&amount<=budget&&amount<=newCap;
   const witness=()=>({budget,amount,flags,old,next});
   report.cases++;
   if(old.allow!==o||next.allow!==n){report.oracleMismatches++;report.firstMismatch??=witness();}
   if(old.next!==(o?budget-amount:budget)||next.next!==(n?budget-amount:budget)){report.stateMismatches++;report.firstMismatch??=witness();}
   if(!old.allow&&next.allow){report.newlyAllowed++;report.firstExpansion??=witness();}
   else if(old.allow&&!next.allow){report.newlyDenied++;report.firstRestriction??=witness();}
   else report.unchanged++;
  }
 }
 report.verdict=report.oracleMismatches||report.stateMismatches?'MISMATCH':report.newlyAllowed?'PERMISSION_EXPANSION':report.newlyDenied?'STRICTER':'EQUIVALENT';
 return report;
}
// Scalar cross-check for the bit-sliced evaluator; no shared bit extraction logic.
export function checkBatch(cap,budget,base,flags){const r=decode(compile(cap)),x=batch(r,budget,base,flags);for(let k=0;k<32;k++){const a=unpack(x,k),b=evaluate(r,budget,base+k,flags);if(a.allow!==b.allow||a.next!==b.next)throw Error('Bit-slice mismatch');}return 32;}
