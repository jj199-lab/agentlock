import {compile,decode,evaluate} from './policy-compiler.mjs';
import {batch,unpack} from './policy-diff.mjs';
export const fixtures=['clean','recipient','nonce','caller','target','cap','state'];
export function fixture(kind){
 if(!fixtures.includes(kind))throw Error('Unknown fixture');
 const p=compile(kind==='cap'?60:40),r=decode(p);
 const flag={recipient:12,nonce:13,caller:10,target:11}[kind];
 if(flag!==undefined)for(const row of r)if(row[0]===0)for(let j=1;j<row.length;j++)if(row[j]===flag)row[j]=1;
 if(kind==='state')r[0]=[1,14]; // retain old least significant budget bit
 return {...p,netlist:'0x'+r.map(([op,...args])=>op.toString(16).padStart(2,'0')+args.map(a=>a.toString(16).padStart(6,'0')).join('')).join('')};
}
export function validatedArtifact(p){
 if(!p||p.width!==8||p.nIn!==12||p.nOut!==1||p.nState!==8||!Number.isInteger(p.gateCount)||p.gateCount<9||p.gateCount>1024||typeof p.netlist!=='string'||p.netlist.length>14338)throw Error('Unsupported artifact dimensions or size');
 const r=decode(p);if(r.at(-1)[0]!==0||r.slice(0,8).some(x=>x[0]!==1)||r.slice(8).some(x=>x[0]!==0)||p.nand!==r.length-8||p.latch!==8)throw Error('Unsupported gate layout');
 return r;
}
export function inspectArtifact(p,expectedCap=40){
 if(!Number.isInteger(expectedCap)||expectedCap<1||expectedCap>255)throw Error('Expected cap must be 1–255');
 const r=validatedArtifact(p),report={schema:'agentlock.regression.v1',expectedCap,gates:r.length,cases:0,falseAllows:0,falseDenials:0,stateMismatches:0,firstFalseAllow:null,firstFalseDenial:null,firstStateMismatch:null};
 for(let budget=0;budget<256;budget++)for(let flags=0;flags<16;flags++)for(let base=0;base<256;base+=32){
 const x=batch(r,budget,base,flags);for(let k=0;k<32;k++){const amount=base+k,actual=unpack(x,k),allow=flags===15&&amount>0&&amount<=budget&&amount<=expectedCap,next=allow?budget-amount:budget;
 const witness=()=>{const replay=evaluate(r,budget,amount,flags);if(replay.allow!==actual.allow||replay.next!==actual.next)throw Error('Scalar replay mismatch');return {budget,amount,flags,expected:{allow,next},actual};};
 report.cases++;if(actual.allow&&!allow){report.falseAllows++;report.firstFalseAllow??=witness();}if(!actual.allow&&allow){report.falseDenials++;report.firstFalseDenial??=witness();}if(actual.next!==next){report.stateMismatches++;report.firstStateMismatch??=witness();}
 }}
 report.verdict=report.falseAllows||report.falseDenials||report.stateMismatches?'SPECIFICATION_MISMATCH':'MATCH';return report;
}
