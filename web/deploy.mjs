import {addr,word,decodeAddress} from './codec.mjs';
const $=id=>document.getElementById(id);
const O='0x1c78d228f991310939e8a6d7bb1f3d608a2c31ca', A='0xad68b2bf371ac27488f358d4e2707f195e46584b', B='0x60e62efa9405d6873c5deabd4e6cc91c25363952', F='0x1f09daefa827f02cbb40967cc91b259763760761', CB='0xf70d1ed4f62cf3780157b0b421b7e2f45bd0991c', CI='0x977f217887e085d298cb3819cdad5a0ee35f29b2', TB='0x41cb2bfd1ccca8f505eedad0181eef44f1b9ce65', HASH='5633c7db8b707da4b95bd88b2759eabec58873ea41c579ca1ccac442cc48c9a5';
const SLOT='0xa3f0ad74e5423aebfd80d3ef4346578335a9a72aeaee59ff6cb3582b35133d50', ISLOT='0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc';
const NETLIST='010000c4010000c8010000cc010000d0010000d4010000d8010000dc010000e00000000e0000020000000e0000160000000200001600000017000018000000190000000000001900001a0000000000001a0000001b00001c0000000e00000e0000001e0000020000001f00001f0000001900001900000021000000000000220000220000002000002000000023000023000000240000250000000f0000030000000f00002700000003000027000000280000290000002a0000260000002a00002b0000002600002b0000002c00002d0000000f00000f0000002f000003000000300000300000002a00002a00000032000026000000330000330000003100003100000034000034000000350000360000001000000400000010000038000000040000380000003900003a0000003b0000370000003b00003c0000003700003c0000003d00003e0000001000001000000040000004000000410000410000003b00003b00000043000037000000440000440000004200004200000045000045000000460000470000001100000500000011000049000000050000490000004a00004b0000004c0000480000004c00004d0000004800004d0000004e00004f0000001100001100000051000005000000520000520000004c00004c0000005400004800000055000055000000530000530000005600005600000057000058000000120000060000001200005a0000000600005a0000005b00005c0000005d0000590000005d00005e0000005900005e0000005f0000600000001200001200000062000006000000630000630000005d00005d0000006500005900000066000066000000640000640000006700006700000068000069000000130000070000001300006b0000000700006b0000006c00006d0000006e00006a0000006e00006f0000006a00006f000000700000710000001300001300000073000007000000740000740000006e00006e0000007600006a0000007700007700000075000075000000780000780000007900007a000000140000080000001400007c0000000800007c0000007d00007e0000007f00007b0000007f0000800000007b000080000000810000820000001400001400000084000008000000850000850000007f00007f0000008700007b0000008800008800000086000086000000890000890000008a00008b000000150000090000001500008d0000000900008d0000008e00008f0000009000008c000000900000910000008c00009100000092000093000000150000150000009500000900000096000096000000900000900000009800008c00000099000099000000970000970000009a00009a0000009b00009c0000009d00009d0000009e00000a0000009f00009f000000a000000b000000a10000a1000000a200000c000000a30000a3000000a400000d000000a50000a50000000000000000000002000002000000a70000a8000000a90000a900000003000003000000aa0000ab000000ac0000ac00000004000004000000ad0000ae000000af0000af00000005000005000000b00000b1000000b20000b200000006000006000000b30000b4000000b50000b500000007000007000000b60000b7000000b80000b800000008000008000000b90000ba000000bb0000bb00000009000009000000bc0000bd000000a60000be000000bf0000bf000000c000001d000000c00000c0000000c200000e000000c10000c3000000c000002e000000c00000c0000000c600000f000000c50000c7000000c000003f000000c00000c0000000ca000010000000c90000cb000000c0000050000000c00000c0000000ce000011000000cd0000cf000000c0000061000000c00000c0000000d2000012000000d10000d3000000c0000072000000c00000c0000000d6000013000000d50000d7000000c0000083000000c00000c0000000da000014000000d90000db000000c0000094000000c00000c0000000de000015000000dd0000df000000c00000c0000000e10000e1';
const names=['Approve factory','Create CPU','Approve materials','Mint NAND','Mint LATCH','Register circuit','Deploy payment','Deploy vault','Authorize recipient','Fund vault'];
const key='agentlock-deploy-196-v1-'+O;
let journal, manifest, ready=false, busy=false, prepared=null;
try{journal=JSON.parse(localStorage.getItem(key)||'null')||{receipts:[],pending:null};}catch{throw Error('Cannot read deployment journal; stop.');}
const assert=(ok,msg)=>{if(!ok)throw Error(msg)};
const delay=ms=>new Promise(resolve=>setTimeout(resolve,ms));
const READ=new Set(['eth_chainId','eth_accounts','eth_call','eth_getStorageAt','eth_getBalance','eth_estimateGas','eth_gasPrice','eth_getTransactionReceipt','eth_getCode']);
let lastRPC=0;
async function rpc(method,params=[]){
 assert(window.ethereum,'MetaMask provider unavailable');
 const read=READ.has(method);
 for(let attempt=0;;attempt++){
   try{
     if(read){await delay(Math.max(0,400-(Date.now()-lastRPC)));lastRPC=Date.now();}
     return await window.ethereum.request({method,params});
   }catch(e){
     const msg=e?.message??String(e);
     if(read&&attempt<2&&/429|rate.limit|HTTP client error|timeout|temporar|network error|503|502/i.test(msg)){await delay(1500*(attempt+1));continue;}
     const err=Error(method+': '+msg);err.code=e?.code;throw err;
   }
 }
}
const norm=x=>String(x||'').toLowerCase();
const eq=(a,b)=>norm(a)===norm(b);
const hex=n=>'0x'+BigInt(n).toString(16);
const call=(to,data)=>rpc('eth_call',[{from:O,to,data},'latest']);
const num=async(to,data)=>BigInt(await call(to,data));
const approval=(spender,n)=>'0x095ea7b3'+addr(spender)+word(n);
const balance=()=>num(B,'0x70a08231'+addr(O));
const allowance=s=>num(B,'0xdd62ed3e'+addr(O)+addr(s));
const materials=(t,id)=>num(t,'0x00fdd58e'+addr(O)+word(id));
const SIGS=Object.freeze({"implementation()":"0x5c60da1b","deployFee()":"0xeb2a5d2c","protocolFee()":"0xb0e21e8a","mintPrice()":"0x6817c76c","TAPEOUT_FEE()":"0xadfb2b69","circuitInfo(uint256)":"0x084d60f1","netlist(uint256)":"0x3fc4be56","owner()":"0x8da5cb5b","agent()":"0xf5ff5c76","processor()":"0xce1b1d43","target()":"0xd4b83992","circuitId()":"0x030c9d5c","approvedRecipient(address)":"0x2b9f39f6","isCPU(address)":"0x5f5a364f","remaining()":"0x55234ec0","nextNonce()":"0xd69c3d30","active()":"0x02fb0c5e"});
const sig=async s=>{assert(SIGS[s],'Unknown ABI signature: '+s);return SIGS[s];};
const getter=async(to,s)=>call(to,await sig(s));
const beacon=async a=>decodeAddress(await rpc('eth_getStorageAt',[a,SLOT,'latest']));
const save=()=>{localStorage.setItem(key,JSON.stringify(journal));render()};
function render(){
 $('evidence').textContent=JSON.stringify(journal,null,2);
 $('next').disabled=!ready||!manifest||busy||!!journal.pending||!!journal.blocked||journal.receipts.length>=10;
 $('send').disabled=!prepared||busy||!!journal.pending||!!journal.blocked;
 $('check').disabled=!ready||busy||!journal.pending||!!journal.blocked;
}
function status(s){$('status').textContent=s;render()}
async function context(){assert(window.ethereum,'MetaMask required');assert(BigInt(await rpc('eth_chainId'))===196n,'Select X Layer (196)');const a=await rpc('eth_accounts');assert(eq(a[0],O),'Select designated owner wallet');}
async function protocol(){
 await context();
 assert(eq(decodeAddress(await rpc('eth_getStorageAt',[F,ISLOT,'latest'])),'0x336e9f0f4c3fee7c8c803377e4dea00293f4ae2a'),'Factory changed');
 assert(eq(decodeAddress(await getter(CB,'implementation()')),CI),'Circuit implementation changed');
 assert(eq(decodeAddress(await getter(TB,'implementation()')),'0x44ebf3345bcf9aB329e7a28E53fd8EcfAd1a5EFE'),'Material implementation changed');
 assert(BigInt(await getter(F,'deployFee()'))===10000000n&&BigInt(await getter(F,'protocolFee()'))===1000000n,'Factory fee changed');
}
function load(raw){
 const t=raw.transactions;assert(Array.isArray(t)&&t.length===10,'Expected 10 rehearsal transactions');
 const funcs=['approve(address,uint256)','createCPU(string,string,string,uint256,uint256)','approve(address,uint256)','mint(uint256,uint256)','mint(uint256,uint256)','tapeout(bytes,uint32,uint32)',null,null,'setRecipient(address,bool)',null];
 const selectors=['0x095ea7b3','0x47f9b5fd','0x095ea7b3','0x1b2ef1ca','0x1b2ef1ca','0x7bd3ac1d','0x60808060','0x6101c080','0xb33480ca','0x'];
 const lengths=[138,778,138,138,138,3210,968,10958,138,2];
 const v=t.map((x,i)=>{const z=x.transaction,d=norm(z.input??z.data??'0x');assert(eq(z.from,O)&&/^0x(?:[0-9a-f]{2})*$/.test(d)&&d.startsWith(selectors[i])&&d.length===lengths[i]&&(x.function??null)===funcs[i],'Manifest mismatch at '+(i+1));assert(BigInt(z.value??0)===(i===5?1300000000000000n:i===9?100000000000000n:0n),'Unexpected value');assert(x.transactionType===(i===6||i===7?'CREATE':'CALL'),'Unexpected transaction type');return {data:d,to:z.to,value:hex(z.value??0)}});
 assert(eq(v[0].to,B)&&v[0].data===approval(F,10000000)&&eq(v[1].to,F),'Factory approval mismatch');
 assert(v[3].data==='0x1b2ef1ca'+word(0)+word(205)&&v[4].data==='0x1b2ef1ca'+word(1)+word(8),'Mint mismatch');
 assert(v[8].data==='0xb33480ca'+addr(O)+word(1),'Recipient mismatch');
 assert(v[5].data.slice(10,202)===word(96)+word(12)+word(1),'Tapeout ABI mismatch');
 const n=Number(BigInt('0x'+v[5].data.slice(202,266)));assert(n===1467,'Netlist length mismatch');
 const suffix=v[7].data.slice(-512);assert(suffix===addr(v[5].to)+word(1)+HASH+addr(CB)+addr(CI)+addr(A)+addr(t[6].contractAddress)+word(100),'Vault arguments mismatch');
 return v;
}
async function verifyCircuit(){
 const p=journal.processor;assert(p&&eq(await beacon(p),CB),'Processor beacon mismatch');
 const info=await call(p,(await sig('circuitInfo(uint256)'))+word(journal.id));
 assert(info==='0x'+word(12)+word(1)+word(8)+word(213),'Circuit metadata mismatch');
 const r=await call(p,(await sig('netlist(uint256)'))+word(journal.id));
 const n=Number(BigInt('0x'+r.slice(66,130)));assert(n===1467,'Netlist length mismatch');
 assert(r.slice(130,130+n*2).toLowerCase()===NETLIST,'Netlist bytes mismatch');
}
async function build(){
 await protocol();const i=journal.receipts.length,t=journal.transistor,p=journal.processor,v=journal.vault;
 const tx={from:O,value:manifest[i].value,data:manifest[i].data};
 if(i===0){assert(await allowance(F)===0n&&await balance()>=12000000n,'Initial BEM or allowance mismatch');tx.to=B;}
 if(i===1){assert(await allowance(F)===10000000n,'Factory allowance mismatch');tx.to=F;}
 if(i>=2&&i<=5){assert(t&&p&&eq(await beacon(t),TB)&&eq(await beacon(p),CB),'CPU identity mismatch');assert(BigInt(await getter(t,'mintPrice()'))===0n&&BigInt(await getter(t,'protocolFee()'))===1000000n,'Mint fee changed');}
 if(i===2){assert(await allowance(F)===0n&&await allowance(t)===0n&&await balance()>=2000000n,'Material allowance or balance mismatch');tx.to=B;tx.data=approval(t,2000000);}
 if(i===3||i===4){assert(await allowance(t)===(i===3?2000000n:1000000n),'Mint allowance mismatch');tx.to=t;}
 if(i===5){assert(await materials(t,0)===205n&&await materials(t,1)===8n&&await allowance(t)===0n,'Material balances mismatch');assert(BigInt(await getter(p,'TAPEOUT_FEE()'))===1300000000000000n,'Tapeout fee changed');tx.to=p;}
 if(i>=6)await verifyCircuit();
 if(i===8||i===9){assert(v&&eq(decodeAddress(await getter(v,'owner()')),O)&&eq(decodeAddress(await getter(v,'agent()')),A),'Vault owner or agent mismatch');tx.to=v;}
 if(i===8){assert(eq(decodeAddress(await getter(v,'processor()')),p)&&eq(decodeAddress(await getter(v,'target()')),journal.target)&&BigInt(await getter(v,'circuitId()'))===BigInt(journal.id),'Vault binding mismatch');}
 if(i===7)tx.data=manifest[7].data.slice(0,-512)+addr(p)+word(journal.id)+HASH+addr(CB)+addr(CI)+addr(A)+addr(journal.target)+word(100);
 if(i===9){assert(BigInt(await call(v,(await sig('approvedRecipient(address)'))+addr(O)))===1n&&BigInt(await rpc('eth_getBalance',[v,'latest']))===0n,'Recipient or initial vault balance mismatch');}
 const gas=BigInt(await rpc('eth_estimateGas',[tx]));const price=BigInt(await rpc('eth_gasPrice'));assert(gas*price*2n<=1000000000000000n,'Gas estimate exceeds 0.001 OKB safety ceiling');assert(BigInt(await rpc('eth_getBalance',[O,'latest']))>=gas*price*2n+BigInt(tx.value),'Insufficient native funds');return {tx,gas:gas.toString(),price:price.toString(),step:i};
}
async function receipt(){
 await context();const pending=journal.pending,r=await rpc('eth_getTransactionReceipt',[pending.hash]);if(!r){status('Pending. Check receipt again; do not resend.');return}
 assert(eq(r.from,O),'Receipt owner mismatch');
 if(BigInt(r.status)!==1n){journal.blocked='Transaction reverted; manual review required';save();throw Error(journal.blocked)}
 const i=pending.step;
 if(i===1){
 const topic='0x1cf3b03a6cf19fa2baba4df148e9dcabedea7f8a5c07840e207e5c089be95d3e';
 const find=b=>r.logs.filter(l=>eq(l.topics[0],topic)&&eq(l.topics[1],'0x'+addr(b)));
 const tt=find(TB),pp=find(CB);assert(tt.length===1&&pp.length===1,'Ambiguous CPU receipt');
 journal.transistor=norm(tt[0].address);journal.processor=norm(pp[0].address);
 assert(eq(await beacon(journal.transistor),TB)&&eq(await beacon(journal.processor),CB),'Receipt beacon mismatch');
 assert(BigInt(await call(F,(await sig('isCPU(address)'))+addr(journal.processor)))===1n,'Unregistered processor');
 }
 if(i===5){
 const transfers=r.logs.filter(l=>eq(l.address,journal.processor)&&eq(l.topics[0],'0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f55a4df523b3ef')&&l.topics.length===4&&eq(l.topics[1],'0x'+word(0))&&eq(l.topics[2],'0x'+addr(O)));
 assert(transfers.length===1,'Ambiguous circuit mint receipt');journal.id=BigInt(transfers[0].topics[3]).toString();await verifyCircuit();
 }
 if(i===6||i===7){assert(/^0x[0-9a-f]{40}$/i.test(r.contractAddress??'')&&(await rpc('eth_getCode',[r.contractAddress,'latest']))!=='0x','Missing deployed bytecode');journal[i===6?'target':'vault']=norm(r.contractAddress);}
 if(i===9){assert(BigInt(await rpc('eth_getBalance',[journal.vault,'latest']))===100000000000000n&&BigInt(await getter(journal.vault,'remaining()'))===100n&&BigInt(await getter(journal.vault,'nextNonce()'))===0n&&BigInt(await getter(journal.vault,'active()'))===1n,'Final vault state mismatch');await verifyCircuit();}
 journal.receipts.push({step:i+1,hash:pending.hash,block:r.blockNumber,gasUsed:r.gasUsed});journal.pending=null;save();status(i===9?'Deployment verified. Copy journal and vault address.':'Confirmed '+names[i]+'. Prepare next transaction.');
}
async function action(fn){if(busy)return;busy=true;render();try{await fn()}catch(e){status('STOP: '+(e?.message??String(e)))}finally{busy=false;render()}}
$('manifest').onchange=()=>action(async()=>{prepared=null;manifest=null;const file=$('manifest').files[0];assert(file,'Choose manifest');const m=load(JSON.parse(await file.text()));const n=1467;assert(m[5].data.slice(266,266+n*2)===NETLIST,'Manifest netlist mismatch');manifest=m;status('Manifest accepted. Use only trusted local compiled bytecode.');});
$('connect').onclick=()=>action(async()=>{await rpc('eth_requestAccounts');await context();ready=true;status(manifest?'Owner connected; manifest accepted.':'Owner connected; select manifest.');});
$('next').onclick=()=>action(async()=>{prepared=null;assert(manifest,'Load rehearsal manifest first');prepared=await build();$('preview').textContent=JSON.stringify({operation:names[prepared.step],...prepared},null,2);status('Inspect transaction. No signature requested yet.');});
$('send').onclick=()=>action(async()=>{const old=prepared;prepared=null;assert(old,'Prepare transaction first');const fresh=await build();assert(JSON.stringify(fresh.tx)===JSON.stringify(old.tx)&&fresh.step===old.step,'Transaction changed; prepare again');assert(BigInt(fresh.gas)*BigInt(fresh.price)<=2n*BigInt(old.gas)*BigInt(old.price),'Gas cost changed; prepare again');journal.pending={step:fresh.step,hash:null};save();try{journal.pending.hash=await rpc('eth_sendTransaction',[fresh.tx]);save()}catch(e){if(e.code===4001){journal.pending=null;save()}else{journal.blocked='Unknown submission status; check wallet activity before continuing';save()}throw e}await receipt();});
$('check').onclick=()=>action(async()=>{assert(journal.pending?.hash,'Missing hash; check wallet activity manually');await receipt()});
window.ethereum?.on?.('accountsChanged',()=>{ready=false;prepared=null;status('Account changed; reconnect owner.')});window.ethereum?.on?.('chainChanged',()=>{ready=false;prepared=null;status('Network changed; reconnect owner.')});render();
