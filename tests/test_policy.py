import unittest,random,json
from pathlib import Path
from circuits.policy import compile_policy,decode,step
class PolicyTests(unittest.TestCase):
    def check(self,w, cases):
        p=compile_policy(w); r=decode(bytes.fromhex(p['netlist'][2:]),p['nIn'],1)
        for budget,amount,flags in cases:
            allow=int(flags==15 and 0<amount<=budget)
            self.assertEqual(step(r,p['nIn'],1,budget,amount|(flags<<w)),(budget-amount if allow else budget,allow),(budget,amount,flags))
    def test_exhaustive_four_bit(self): self.check(4,((b,a,f) for b in range(16) for a in range(16) for f in range(16)))
    def test_all_eight_bit_amount_budget_pairs(self): self.check(8,((b,a,15) for b in range(256) for a in range(256)))
    def test_all_flags_boundaries(self): self.check(8,((b,a,f) for b in (0,1,127,128,254,255) for a in (0,1,127,128,254,255) for f in range(16)))
    def test_random(self):
        r=random.Random(196); self.check(8,((r.randrange(256),r.randrange(256),r.randrange(16)) for _ in range(2048)))
    def test_generated_matches(self): self.assertEqual(json.loads(Path('circuits/policy.json').read_text()),compile_policy())
    def test_invalid(self):
        for v in (b'\x02',b'\x00',bytes.fromhex('00000004000000'),bytes.fromhex('010000ff')):
            with self.assertRaises(ValueError): decode(v,2,1)
    def test_sequence(self):
        p=compile_policy(); r=decode(bytes.fromhex(p['netlist'][2:]),12,1); budget=100
        for amount,flags,expected in [(40,15,(60,1)),(70,15,(60,0)),(10,14,(60,0)),(60,15,(0,1)),(1,15,(0,0))]:
            result=step(r,12,1,budget,amount|(flags<<8)); self.assertEqual(result,expected); budget=result[0]
