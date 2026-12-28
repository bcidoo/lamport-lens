<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none';style-src 'unsafe-inline';script-src 'unsafe-inline';form-action 'none'">
<title>Lamport Lens · Solana</title>
<style>
*{box-sizing:border-box}body{background:#0c1521;color:#eff6ff;font:16px/1.5 system-ui;margin:0}main{max-width:1060px;margin:auto;padding:32px 4%}h1{font-size:clamp(32px,6vw,56px);letter-spacing:-2px;margin:12px 0 0}small,strong{color:#65dec4}small{letter-spacing:2px}p{color:#b6c6d8}button,select,textarea{border:1px solid #40526c;background:#142538;color:inherit;font:inherit;border-radius:9px;padding:9px;max-width:100%}button,select{cursor:pointer}button:hover,button:focus{border-color:#65dec4}button{margin:0 5px 8px 0}button:first-child{background:#65dec4;color:#082636;font-weight:700}section{border-top:1px solid #34475d;padding:18px 0;margin-top:12px}textarea{width:100%;font:14px/1.5 monospace}h2{font-size:20px;margin:8px 0 14px}#cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(212px,1fr));gap:10px;margin:15px 0}article,output{display:block;background:#17293c;padding:16px;border-radius:12px;overflow-wrap:anywhere}b{display:block;font:600 21px/2 monospace}label{display:flex;justify-content:space-between;align-items:center;gap:10px;margin:8px 0}output{border-left:4px solid #e9b96b;margin-top:16px}summary{cursor:pointer;color:#85c4ff;margin:12px 0}#status{color:#f4c07a}select{min-width:105px}#account{width:100%}
</style>
<main><small>SOLANA &nbsp; / &nbsp; OFFLINE DEVELOPER TOOL</small><h1>Lamport Lens</h1>
<p>Reconcile a transaction in SOL. No wallet connection, network requests or saved data.</p>
<section><h2>01 &nbsp; Inspect a receipt</h2>
<div><button id="example">Sample transfer</button><button id="failed">Failed transaction</button><button id="sponsored">Sponsored fee</button></div>
<details><summary>Inspect or replace the sample JSON</summary><p>Only paste public getTransaction results. Never paste keys or recovery phrases. Samples use fictional account names.</p>
<textarea id="raw" aria-label="Public transaction JSON" rows="8" maxlength="1000000" spellcheck="false" autocomplete="off"></textarea><button id="parse">Read JSON</button></details>
<p id="status" role="status"></p><select id="account" aria-label="Account"></select><div id="cards"></div>
<p id="note"></p><p>Other change includes transfers and account rent. Native SOL only. A historical receipt cannot predict future costs or establish safety.</p></section>
<section><h2>02 &nbsp; Check a zero-spend task</h2><p>Independent checklist. A recorded outflow flags a cost for review. An absence of outflows leaves the fee question open.</p>
<div id="questions"></div><output id="result" aria-live="polite"></output></section></main>
<script>
/*CORE*/
const $=id=>document.getElementById(id);
const labels={secret:'Asked for a recovery phrase or private key?',deposit:'Deposit or purchase required?',fee:'Any fee, required payment or observed outflow?',signature:'Wallet connection or signature requested?',verified:'Official source, eligibility and deadline verified?'};
const messages={stop:'Stop. Never share secrets.',skip:'Skip. Outside a zero budget.',hold:'Pause for further checks.',review:'Ready for manual review. No safety or payout guarantee.'};
const fields={};
function decide(){
 const answers=Object.fromEntries(Object.entries(fields).map(([k,v])=>[k,[null,false,true][v.selectedIndex]]));
 const q=checkTask(answers);
 $('result').textContent=messages[q.status]+' '+q.reasons.map(k=>({secret:'Secret requested.',fee:'Cost flagged.',deposit:'Funding required.',verified:'Unverified source or terms.',signature:'Account access requested.',unknown:'Some answers are missing.'})[k]).join(' ');
}
for(const [k,v] of Object.entries(labels)){
 const l=document.createElement('label'),s=document.createElement('select');l.textContent=v;
 for(const t of ['Unknown','No','Yes'])s.add(new Option(t));
 l.append(s);$('questions').append(l);fields[k]=s;s.onchange=decide;
}
let data;
function show(i){
 const a=readReceipt(data,i);
 $('status').textContent=(a.failed?'Failed':'Successful')+' · Network fee '+sol(a.totalFee)+' SOL · Charged to account #0';
 $('cards').replaceChildren();
 for(const [label,n] of [['Net SOL change',a.delta],['Fee paid here',a.fee],['Other change',a.residual]]){
  const el=document.createElement('article'),b=document.createElement('b');el.textContent=label;b.textContent=sol(n);b.style.color=n<0n?'#ffad99':'#8be9d6';el.append(b);$('cards').append(el)
 }
 $('note').textContent='Before '+sol(a.before)+' SOL → After '+sol(a.after)+' SOL.'+(a.tokenData?' Token balances present and excluded.':'');
 fields.fee.selectedIndex=a.spend?2:0;fields.fee.disabled=a.spend;decide();
}
function clearView(){
 data=null;$('status').textContent='Select Read JSON to refresh.';$('cards').replaceChildren();$('account').replaceChildren();$('note').textContent='';
 for(const s of Object.values(fields)){s.selectedIndex=0;s.disabled=false}decide();
}
function parse(i=0){
 clearView();try{
 data=JSON.parse($('raw').value);const a=readReceipt(data,i);
 a.keys.forEach((k,j)=>$('account').add(new Option('#'+j+'  '+k,j)));
 $('account').selectedIndex=i;show(i)
 }catch{clearView();$('status').textContent='Cannot read this receipt. Use complete getTransaction JSON with safe integer lamports.'}
}
function sample(kind){
 const fail=kind===1;
 $('raw').value=JSON.stringify({transaction:{message:{accountKeys:['Example payer','Example recipient']}},meta:{err:fail?{InstructionError:[0,'Example']}:null,fee:5000,preBalances:[2000000000,1000000000],postBalances:fail?[1999995000,1000000000]:kind===2?[1999995000,1000000000]:[1499995000,1500000000]}},null,2);parse(kind===2?1:0);
}
$('account').onchange=()=>show($('account').selectedIndex);$('raw').oninput=clearView;$('parse').onclick=()=>parse();
['example','failed','sponsored'].forEach((id,i)=>$(id).onclick=()=>sample(i));sample(0)
</script></html>
