#!/usr/bin/env python3
"""Verify the mined payment and test the vault at its post-execution block.
No signing, funding, state overrides, or transaction submissions.
"""
import json, os, pathlib, subprocess, time, re

ROOT = pathlib.Path(__file__).resolve().parents[1]
J = json.loads((ROOT / "web/mainnet.json").read_text())
E = json.loads((ROOT / "web/execution.json").read_text())
RPC = os.environ.get("XLAYER_RPC_URL", "https://rpc.xlayer.tech")
V, O, A, T, P = (J[k] for k in ("vault", "owner", "agent", "target", "processor"))
BLOCK = str(int(E["block"], 16))
BEFORE = str(int(E["preflightBlock"], 16))
OTHER = "0x000000000000000000000000000000000000dead"

def local(*args):
    return subprocess.check_output(["cast", *args], text=True).strip()

def rpc(*args):
    # All callers use read-only RPC operations. Never retry a decoded revert.
    transient = re.compile(
        r"connection closed|connection reset|connection refused|operation was canceled|"
        r"timed? ?out|timeout|temporary failure|failed to lookup|dns error|"
        r"too many requests|rate.limit|\b429\b|\b502\b|\b503\b|\b504\b|"
        r"HTTP client error|failed to retrieve chain ID from fork endpoint",
        re.I,
    )
    for attempt in range(5):
        time.sleep(.8 if attempt == 0 else min(2 ** attempt, 16))
        try:
            p = subprocess.run(["cast", *args, "--rpc-url", RPC],
                               text=True, capture_output=True, timeout=120)
        except subprocess.TimeoutExpired:
            p = subprocess.CompletedProcess(["cast", *args], 124, "", "RPC subprocess timeout")
        if p.returncode == 0 or "revert" in p.stderr.lower():
            return p
        if not transient.search(p.stderr) or attempt == 4:
            return p
        print(f"RPC retry {attempt+1}/4: {args[0]} (transient transport error)", flush=True)

def read(*args):
    p = rpc(*args)
    if p.returncode:
        raise SystemExit("RPC ERROR: " + p.stderr)
    return p.stdout.strip()

def check(ok, message):
    if not ok:
        raise SystemExit("FAIL: " + message)

def same(a, b):
    return str(a).lower() == str(b).lower()

def number(x):
    return int(x, 16) if str(x).startswith("0x") else int(x)

def call(address, signature, *args, block=BLOCK):
    return read("call", address, signature, *args, "--block", block).split()[0]

def calldata(amount, recipient=O, target=T, nonce=1):
    pay = local("calldata", "pay(address,uint256)", recipient, str(amount))
    return local("calldata", "execute(address,bytes,uint256)", target, pay, str(nonce))

def state(block):
    return {
        "budget": number(call(V, "remaining()(uint8)", block=block)),
        "nonce": str(number(call(V, "nextNonce()(uint256)", block=block))),
        "balance": str(number(read("balance", V, "--block", block)))
    }

check(read("chain-id") == "196", "wrong chain")
receipt = json.loads(read("receipt", E["hash"], "--json"))
tx = json.loads(read("rpc", "eth_getTransactionByHash", E["hash"]))
check(isinstance(tx, dict), "missing transaction object")
check(same(tx.get("hash"), E["hash"]), "transaction hash")
check(number(tx["blockNumber"]) == number(E["block"]), "transaction block")
check(number(receipt["status"]) == 1, "receipt reverted")
for k in ("transactionHash", "from", "to"):
    check(same(receipt[k], {"transactionHash": E["hash"], "from": A, "to": V}[k]), k)
for k in ("blockNumber", "gasUsed", "effectiveGasPrice"):
    check(number(receipt[k]) == number(E["block" if k == "blockNumber" else k]), k)
check(number(receipt["gasUsed"]) * number(receipt["effectiveGasPrice"]) == number(E["feeWei"]), "fee")
check(same(tx.get("from"), A) and same(tx.get("to"), V) and same(tx.get("input"), calldata(40, nonce=0)) and number(tx["value"]) == 0, "mined transaction calldata")
print("PASS receipt and standard RPC transaction object", flush=True)
topic = local("keccak", "Executed(uint256,address,uint8,uint8)")
word = lambda n: format(n, "064x")
events = [l for l in receipt["logs"] if same(l["address"], V) and l["topics"] and same(l["topics"][0], topic)]
check(len(events) == 1, "Executed event count")
ev = events[0]
check(len(ev["topics"]) == 3 and number(ev["topics"][1]) == 0 and number(ev["topics"][2]) == number(O) and same(ev["data"], "0x" + word(40) + word(60)), "Executed event values")
check(state(BEFORE) == E["before"], "preflight snapshot")
check(state(BLOCK) == E["after"], "post-payment snapshot")
for k, a in (("owner", O), ("agent", A), ("target", T), ("processor", P)):
    check(same(call(V, k + "()(address)"), a), k)
check(call(V, "active()(bool)") == "true", "active")
check(call(V, "approvedRecipient(address)(bool)", O) == "true", "owner recipient")
check(call(V, "approvedRecipient(address)(bool)", OTHER) == "false", "substitute recipient")
check(number(call(V, "circuitId()(uint256)")) == 1, "circuit ID")
check(number(call(V, "UNIT()(uint256)")) == 10**12, "unit")
nl = call(P, "netlist(uint256)(bytes)", J["id"])
check(same(local("keccak", nl), J["netlistHash"]), "netlist hash")
print("PASS mined payment receipt, calldata, event, fee and state snapshots", flush=True)
print("Pinned post-payment block:", BLOCK, flush=True)
denied = local("sig", "Denied()").lower()
cases = [
    ("valid residual payment", A, calldata(40), True, 40, 15),
    ("over-budget payment", A, calldata(70), False, 70, 15),
    ("recipient substitution", A, calldata(10, recipient=OTHER), False, 10, 11),
    ("target substitution", A, calldata(10, target=OTHER), False, 10, 13),
    ("replayed nonce 0", A, calldata(10, nonce=0), False, 10, 7),
    ("unauthorized caller", O, calldata(10), False, 10, 14),
    ("zero amount", A, calldata(0), False, 0, 15),
    ("exact remaining budget", A, calldata(60), True, 60, 15),
    ("future nonce 2", A, calldata(10, nonce=2), False, 10, 7),
]
failures = 0
for name, sender, data, allow, amount, flags in cases:
    # Direct circuit evaluation at the same pinned block: compare both output and next state.
    d = read("call", P, "step(uint256,bytes,bytes)(bytes,bytes)", J["id"], "0x3c", "0x"+format(amount,"02x")+format(flags,"02x"), "--block", BLOCK)
    words = d.split()
    expected = ["0x"+format(60-amount if allow else 60,"02x"), "0x01" if allow else "0x00"]
    circuit_ok = [x.lower() for x in words] == expected
    p = rpc("call", V, data, "--from", sender, "--block", BLOCK)
    if p.returncode == 0 and p.stdout.strip() == "0x":
        observed = "ALLOW"
    elif p.returncode and ("revert" in p.stderr.lower()) and re.search(r"(?<![0-9a-f])"+re.escape(denied)+r"(?![0-9a-f])",p.stderr.lower()):
        observed = "DENY"
    else:
        observed = "INCONCLUSIVE"
    expected_label = "ALLOW" if allow else "DENY"
    ok = circuit_ok and observed == expected_label
    print(("PASS" if ok else "NOT PASS"), name, "| circuit:", "match" if circuit_ok else repr(d), "| vault:", observed, flush=True)
    if not ok:
        failures += 1
        print((p.stderr or p.stdout).strip(), flush=True)
check(state(BLOCK) == E["after"], "pinned state changed")
check(failures == 0, str(failures)+" benchmark cases not verified")
print("BENCHMARK COMPLETE: 9/9 circuit + vault preflight cases; no transactions submitted.")
