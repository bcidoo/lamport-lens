// getTransaction JSON or jsonParsed, native balances only.
globalThis.readReceipt = function (input, index=0) {
  const tx=input?.result??input, m=tx?.meta, msg=tx?.transaction?.message;
  const invalid=()=>{throw Error('Expected complete getTransaction JSON with safe integer lamports.')};
  const valid=n=>Number.isSafeInteger(n)&&n>=0;
  if(!m||!Object.hasOwn(m,'err')||!valid(m.fee)||!Array.isArray(msg?.accountKeys)||!msg.accountKeys.length)invalid();
  const keys=msg.accountKeys.map(k=>typeof k==='string'?k:k?.pubkey);
  if(typeof msg.accountKeys[0]==='string' && m.loadedAddresses){
    const {writable,readonly}=m.loadedAddresses;
    if(!Array.isArray(writable)||!Array.isArray(readonly))invalid();
    keys.push(...writable,...readonly);
  }
  if(!valid(index)||index>=keys.length||keys.some(k=>typeof k!=='string'||!k.trim())||
    [m.preBalances,m.postBalances].some(b=>!Array.isArray(b)||b.length!==keys.length||!b.every(valid)))invalid();
  const before=BigInt(m.preBalances[index]),after=BigInt(m.postBalances[index]);
  const fee=index===0?BigInt(m.fee):0n,delta=after-before;
  const residual=delta+fee;
  return {keys,index,failed:m.err!==null,before,after,fee,totalFee:BigInt(m.fee),delta,residual,
    spend:fee>0n||residual<0n,tokenData:[m.preTokenBalances,m.postTokenBalances].some(b=>b?.length>0)};
};
globalThis.sol=n=>(n<0n?'-':'')+(n<0n?-n:n).toString().padStart(10,'0').replace(/(\d{9})$/,'.$1');
