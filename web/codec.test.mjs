import test from 'node:test';import assert from 'node:assert/strict';import {word,addr,payment,execution,policy,dynamic} from './codec.mjs';
const a='0x'+'12'.repeat(20),p=payment('0x12345678',a,40);
test('payment encoding',()=>{assert.equal(p.length,138);assert.equal(p.slice(-64),word(40));assert.equal(p.slice(10,74),addr(a));});
test('dynamic execution encoding',()=>{const x=execution('0xabcdef12',a,p,3);assert.equal(x.slice(74,138),word(96));assert.equal(x.slice(138,202),word(3));assert.equal(x.slice(202,266),word(68));assert.equal(x.slice(266,402),p.slice(2));});
test('budget policy exhaustive',()=>{for(let b=0;b<256;b++)for(let a=0;a<256;a++)for(let f=0;f<16;f++){const x=policy(b,a,f);const ok=f===15&&a>0&&a<=b;assert.equal(x.allow,ok);assert.equal(x.next,ok?b-a:b);}});
test('reject invalid values',()=>{assert.throws(()=>word(-1));assert.throws(()=>addr('0x0'));assert.throws(()=>dynamic('x'));assert.throws(()=>policy(256,1,15));});
