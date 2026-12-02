export const address = x => /^0x[0-9a-f]{40}$/i.test(x);
export function word(x){const n=BigInt(x);if(n<0n||n>=2n**256n)throw Error('Invalid uint256');return n.toString(16).padStart(64,'0');}
export function addr(x){if(!address(x))throw Error('Invalid address');return x.slice(2).toLowerCase().padStart(64,'0');}
export function dynamic(hex){if(!/^([0-9a-f]{2})*$/i.test(hex))throw Error('Invalid bytes');return word(hex.length/2)+hex.padEnd(Math.ceil(hex.length/64)*64,'0');}
export function payment(sel,recipient,amount){return sel+addr(recipient)+word(amount);}
export function execution(sel,target,data,nonce){return sel+addr(target)+word(96)+word(nonce)+dynamic(data.slice(2));}
export function policy(b,a,f){if(!Number.isInteger(b)||b<0||b>255||!Number.isInteger(a)||a<0||a>255||!Number.isInteger(f)||f<0||f>15)throw Error('Invalid circuit input');const allow=f===15&&a>0&&a<=b;return {allow,next:allow?b-a:b};}
export function decodeAddress(hex){if(!/^0x[0-9a-f]{64}$/i.test(hex))throw Error('Invalid ABI word');return '0x'+hex.slice(-40);}
