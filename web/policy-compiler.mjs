// TAP-02 restricted NAND/LATCH compiler. No wallet or network dependencies.
export function compile(cap=255){
 if(!Number.isInteger(cap)||cap<1||cap>255)throw Error('Cap must be an integer from 1 to 255');
 const n=12,r=[],gate=(op,...args)=>(r.push([op,...args]),2+n+r.length-1);
 const nand=(a,b)=>gate(0,a,b),inv=a=>nand(a,a),and=(a,b)=>inv(nand(a,b)),or=(a,b)=>nand(inv(a),inv(b));
 const xor=(a,b)=>{const t=nand(a,b);return nand(nand(a,t),nand(b,t))};
 const mux=(s,a,b)=>nand(nand(s,a),nand(inv(s),b));
 const q=Array.from({length:8},()=>gate(1,0));let borrow=0;const diff=[];
 for(let i=0;i<8;i++){const a=q[i],x=2+i,t=xor(a,x);diff.push(xor(t,borrow));borrow=or(and(inv(a),x),and(inv(t),borrow));}
 let allow=inv(borrow);
 for(let i=0;i<4;i++)allow=and(allow,10+i);
 let nonzero=0;for(let i=0;i<8;i++)nonzero=or(nonzero,2+i);allow=and(allow,nonzero);
 // Additional unsigned constant comparison: cap - amount must not borrow.
 if(cap!==255){let cb=0;for(let i=0;i<8;i++){const x=2+i;cb=((cap>>i)&1)?and(x,cb):or(x,cb);}allow=and(allow,inv(cb));}
 for(let i=0;i<8;i++)r[i]=[1,mux(allow,diff[i],q[i])];
 inv(inv(allow));
 const netlist='0x'+r.map(([op,...args])=>op.toString(16).padStart(2,'0')+args.map(a=>a.toString(16).padStart(6,'0')).join('')).join('');
 return {width:8,nIn:12,nOut:1,nState:8,gateCount:r.length,nand:r.length-8,latch:8,cap,netlist};
}
export function decode(p){
 const hex=p.netlist.slice(2),r=[];if(!/^0x(?:[0-9a-f]{2})+$/i.test(p.netlist))throw Error('Invalid bytes');
 for(let i=0;i<hex.length;){const op=parseInt(hex.slice(i,i+2),16),count=op===0?2:op===1?1:0;if(!count||i+2+6*count>hex.length)throw Error('Invalid record');const args=Array.from({length:count},(_,j)=>parseInt(hex.slice(i+2+j*6,i+8+j*6),16));if(op===0&&args.some(a=>a>=14+r.length))throw Error('Forward NAND');r.push([op,...args]);i+=2+count*6;}
 if(r.length!==p.gateCount||r.filter(x=>x[0]===1).length!==8||r.some(x=>x[0]===1&&x[1]>=14+r.length))throw Error('Invalid circuit metadata');return r;
}
export function evaluate(records,budget,amount,flags){
 if(![budget,amount,flags].every(Number.isInteger)||budget<0||budget>255||amount<0||amount>255||flags<0||flags>15)throw Error('Invalid inputs');
 const input=amount|(flags<<8),s=[0,1],l=[];
 for(let i=0;i<12;i++)s.push((input>>i)&1);
 for(const [op,a,b] of records){if(op===0)s.push(1-(s[a]&s[b]));else{s.push((budget>>l.length)&1);l.push(a);}}
 let next=0;for(let i=0;i<l.length;i++)next|=s[l[i]]<<i;return {allow:s[s.length-1]===1,next,signals:s};
}
export function verify(p){const r=decode(p);let cases=0;for(let b=0;b<256;b++)for(let a=0;a<256;a++){const x=evaluate(r,b,a,15),ok=a>0&&a<=b&&a<=p.cap;if(x.allow!==ok||x.next!==(ok?b-a:b))throw Error('Arithmetic mismatch');cases++;}for(const b of [0,1,127,128,255])for(const a of [0,1,127,128,255])for(let f=0;f<15;f++){const x=evaluate(r,b,a,f);if(x.allow||x.next!==b)throw Error('Flag mismatch');cases++;}return cases;}
