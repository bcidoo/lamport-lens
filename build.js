const fs=require('node:fs'),assert=require('node:assert/strict'),vm=require('node:vm');
process.chdir(__dirname);
const read=f=>fs.readFileSync(f,'utf8');
const html=read('index.tpl').replace('/*CORE*/',()=>read('check.js')+'\n'+read('receipt.js'));
const elements={};
function element(){return {children:[],style:{},selectedIndex:0,append(x){this.children.push(x)},add(x){this.append(x)},replaceChildren(){this.children=[]}}}
for(const m of html.matchAll(/ id="(\w+)"/g))elements[m[1]]=element();
const document={getElementById:k=>elements[k],createElement:element};
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0],{document,Option:function(t){this.text=t}});
assert.equal(elements.cards.children.length,3);
assert.match(elements.result.textContent,/Skip/);
elements.failed.onclick();assert.match(elements.status.textContent,/Failed/);
assert.equal(elements.cards.children[2].children[0].textContent,'0.000000000');
elements.sponsored.onclick();assert.match(elements.result.textContent,/Pause/);
elements.account.selectedIndex=0;elements.account.onchange();assert.match(elements.result.textContent,/Skip/);
elements.raw.value='{}';elements.parse.onclick();assert.equal(elements.cards.children.length,0);
assert.match(elements.status.textContent,/Cannot/);
console.log('Demo logic passed');
if(process.argv[2])fs.writeFileSync(process.argv[2],html,{flag:'wx'});
