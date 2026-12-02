"""TAP-02 NAND/LATCH compiler for a bounded, stateful spending policy."""
import json
from pathlib import Path

class Builder:
    def __init__(self, n): self.n=n; self.records=[]
    def gate(self, op, *args):
        i=2+self.n+len(self.records); self.records.append((op,*args)); return i
    def nand(self,a,b): return self.gate(0,a,b)
    def inv(self,a): return self.nand(a,a)
    def and_(self,a,b): return self.inv(self.nand(a,b))
    def or_(self,a,b): return self.nand(self.inv(a),self.inv(b))
    def xor(self,a,b):
        t=self.nand(a,b); return self.nand(self.nand(a,t),self.nand(b,t))
    def mux(self,s,a,b): return self.nand(self.nand(s,a),self.nand(self.inv(s),b))
    def encode(self): return b''.join(bytes([r[0]])+b''.join(x.to_bytes(3,'big') for x in r[1:]) for r in self.records)

def compile_policy(width=8):
    if not 1<=width<=16: raise ValueError('width')
    # inputs: amount bits then caller/target/recipient/nonce authorization flags
    b=Builder(width+4); q=[b.gate(1,0) for _ in range(width)]
    borrow=0; diff=[]
    for i,a in enumerate(q):
        x=2+i; t=b.xor(a,x); diff.append(b.xor(t,borrow))
        borrow=b.or_(b.and_(b.inv(a),x),b.and_(b.inv(t),borrow))
    allow=b.inv(borrow)
    for i in range(4): allow=b.and_(allow,2+width+i)
    nonzero=0
    for i in range(width): nonzero=b.or_(nonzero,2+i)
    allow=b.and_(allow,nonzero)
    for i in range(width): b.records[i]=(1,b.mux(allow,diff[i],q[i]))
    b.inv(b.inv(allow)) # output must be last signal
    return {'nIn':width+4,'nOut':1,'nState':width,'gateCount':len(b.records),'nand':len(b.records)-width,'latch':width,'netlist':'0x'+b.encode().hex(),'width':width}

def decode(netlist,nin,nout):
    if not 0<=nin<=65536 or not 1<=nout<=65536: raise ValueError('arity')
    records=[]; pos=0
    while pos<len(netlist):
        op=netlist[pos]; size={0:7,1:4}.get(op)
        if size is None or pos+size>len(netlist): raise ValueError('opcode/length')
        args=tuple(int.from_bytes(netlist[j:j+3],'big') for j in range(pos+1,pos+size,3))
        if op==0 and max(args)>=2+nin+len(records): raise ValueError('forward NAND')
        records.append((op,*args)); pos+=size
    if len(records)<nout or 2+nin+len(records)>2**24: raise ValueError('signal count')
    if any(r[0]==1 and r[1]>=2+nin+len(records) for r in records): raise ValueError('latch range')
    return records

def step(records,nin,nout,state,inputs):
    s=[0,1]+[(inputs>>i)&1 for i in range(nin)]; latches=[]
    for r in records:
        if r[0]==0: s.append(1-(s[r[1]]&s[r[2]]))
        else: s.append((state>>len(latches))&1); latches.append(r[1])
    return sum(s[d]<<i for i,d in enumerate(latches)),sum(v<<i for i,v in enumerate(s[-nout:]))

def generate():
    p=compile_policy(); path=Path(__file__).with_name('policy.json'); path.write_text(json.dumps(p,indent=2)+'\n'); return p
if __name__=='__main__':
    p=generate(); print({k:v for k,v in p.items() if k!='netlist'})
