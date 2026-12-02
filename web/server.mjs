import http from 'node:http';
import {readFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
const signatures=['owner()','agent()','processor()','circuitId()','target()','remaining()','nextNonce()','active()','UNIT()','approvedRecipient(address)','execute(address,bytes,uint256)','pay(address,uint256)','step(uint256,bytes,bytes)'];
const selectors=Object.fromEntries(signatures.map(s=>[s,execFileSync('cast',['sig',s],{encoding:'utf8'}).trim()]));
const files={'/mechanics.mjs':['mechanics.mjs','text/javascript'],'/motion.mjs':['motion.mjs','text/javascript'],'/':['index.html','text/html'],'/app.mjs':['app.mjs','text/javascript'],'/style.css':['style.css','text/css'],'/codec.mjs':['codec.mjs','text/javascript']};
http.createServer((req,res)=>{try{if(!['GET','HEAD'].includes(req.method)){res.writeHead(405).end();return;} const pathname=new URL(req.url,'http://localhost').pathname;if(pathname==='/selectors.json'){res.writeHead(200,{'Content-Type':'application/json'}).end(JSON.stringify(selectors));return;}const f=files[pathname];if(!f){res.writeHead(404).end();return;}res.writeHead(200,{'Content-Type':f[1],'Cache-Control':'no-store'}).end(readFileSync(new URL(f[0],import.meta.url)));}catch{res.writeHead(500).end('Server error');}}).listen(4173,'127.0.0.1',()=>console.log('AgentLock: http://localhost:4173'));
