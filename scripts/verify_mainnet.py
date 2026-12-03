#!/usr/bin/env python3
"""Read-only mainnet receipt and initial-state checks. No signing."""
import json, pathlib, subprocess, os, time
J=json.loads((pathlib.Path(__file__).resolve().parents[1]/"web/mainnet.json").read_text())
RPC=os.getenv("XLAYER_RPC_URL","https://rpc.xlayer.tech")
def cast(*args):
    time.sleep(.45)
    return subprocess.check_output(["cast",*args,"--rpc-url",RPC],text=True).strip()
def check(ok,msg):
    if not ok: raise SystemExit("FAIL: "+msg)
def same(a,b): return str(a).lower()==str(b).lower()
def val(x): return int(x,16) if isinstance(x,str) and x.startswith("0x") else int(x)
def call(a,s,*args): return cast("call",a,s,*args,"--block",str(block)).split()[0]
check(cast("chain-id")=="196","chain")
total=0
fee=0
for item in J["receipts"]:
    r=json.loads(cast("receipt",item["hash"],"--json"))
    i=item["step"]
    check(val(r["status"])==1 and same(r["transactionHash"],item["hash"]) and same(r["from"],J["owner"]),"receipt "+str(i))
    check(val(r["blockNumber"])==val(item["block"]) and val(r["gasUsed"])==val(item["gasUsed"]),"journal mismatch "+str(i))
    if i in (7,8): check(same(r["contractAddress"],J["target" if i==7 else "vault"]),"creation address")
    total+=val(r["gasUsed"])
    fee+=val(r["gasUsed"])*val(r["effectiveGasPrice"])
    print("PASS receipt",i,"gas",val(r["gasUsed"]))
block=val(J["receipts"][-1]["block"])
v=J["vault"];p=J["processor"]
for k in ("owner","agent","processor","target"):
    check(same(call(v,k+"()(address)"),J[k]),k)
for k,n in [("remaining",100),("nextNonce",0),("circuitId",1),("UNIT",10**12)]:
    check(val(call(v,k+"()(uint256)"))==n,k)
check(call(v,"active()(bool)")=="true","active")
check(call(v,"approvedRecipient(address)(bool)",J["owner"])=="true","recipient")
check(val(cast("balance",v,"--block",str(block)))==10**14,"vault initial funding")
check(same(call(v,"netlistHash()(bytes32)"),J["netlistHash"]),"vault hash")
nl=call(p,"netlist(uint256)(bytes)",J["id"])
check(same(subprocess.check_output(["cast","keccak",nl],text=True).strip(),J["netlistHash"]),"processor hash")
check(call("0x1f09DAeFA827f02CBb40967cc91b259763760761","isCPU(address)(bool)",p)=="true","processor registry")
print("PASS initial state at block",block)
print("Total receipt gas:",total)
print("Total effective execution gas fee (wei):",fee)
print("VERIFICATION COMPLETE (receipt and initial state checks; not an audit)")
