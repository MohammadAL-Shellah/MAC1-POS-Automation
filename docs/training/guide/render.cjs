// node render.cjs <html> <pdf> <en|ar>. Arabic: every text of the page is looked up in ar.json (key = English text).
// A text without a translation stays English and is written to ar_missing.json.
const {createRequire}=require('module');const path=require('path'),fs=require('fs');const r=createRequire(path.resolve('../../../x.js'));
let pw;try{pw=r('@playwright/test')}catch{pw=r('playwright')}
const [,,HTML,PDF,LANG='en']=process.argv;const ar=LANG==='ar';
(async()=>{const b=await pw.chromium.launch();const p=await b.newPage();await p.goto('file:///'+path.resolve(HTML).replace(/\\/g,'/'));await p.waitForLoadState('load');
const bad=await p.$$eval('img',a=>a.filter(i=>!i.naturalWidth).map(i=>i.src));if(bad.length)throw new Error('missing '+bad);
if(ar||LANG==='units'){const D=fs.existsSync('ar.json')?JSON.parse(fs.readFileSync('ar.json','utf8')):{};
const miss=await p.evaluate(({D,css})=>{const miss=[];const clean=s=>s.replace(/\s+/g,' ').trim();
 const wrap=e=>{for(const n of [...e.childNodes]){if(n.nodeType===1){wrap(n);continue}if(n.nodeType!==3)continue;
  const parts=n.data.split(/([A-Za-z0-9](?:[A-Za-z0-9 .,&'%:=\/+\-_]|\([A-Za-z0-9 .,&'%:=\/+\-_]*\))*(?:[A-Za-z0-9%]|\([A-Za-z0-9 .,&'%:=\/+\-_]*\))|[A-Za-z0-9])/);if(parts.length<2||!/[\u0600-\u06ff]/.test(e.closest('[data-u]').textContent))continue;
  const f=document.createDocumentFragment();parts.forEach((t,i)=>{if(i%2){const x=document.createElement('bdi');x.dir='ltr';x.textContent=t;f.append(x)}else f.append(t)});n.replaceWith(f)}};
 const go=e=>{if(/^(STYLE|SCRIPT|IMG)$/.test(e.tagName))return;const own=[...e.childNodes].some(n=>n.nodeType===3&&/[A-Za-z]/.test(n.data));
  if(!own){[...e.children].forEach(go);return}
  const k=clean(e.innerHTML);e.dataset.u=1;let v=D[k];const m=k.match(/^Picture (\d+)\.$/);if(m)v=`الصورة ${m[1]}.`;const o=k.match(/^Version ([\d.]+)$/);if(o)v=`النسخة ${o[1]}`;
  if(v===undefined){miss.push(k)}else if(v!==''){e.innerHTML=v;wrap(e);if(getComputedStyle(e).display==='flex'){const s=document.createElement('span');[...e.childNodes].filter(n=>!/^(EM|I)$/.test(n.nodeName)).forEach(n=>s.append(n));const em=e.querySelector('em');em?em.before(s):e.append(s)}}};
 go(document.body);document.documentElement.lang='ar';document.documentElement.dir='rtl';document.title='دليل المتدرب: Master Portal و Portal و MAC1';const s=document.createElement('style');s.textContent=css;document.head.append(s);
 document.querySelectorAll('td').forEach(x=>{const t=x.textContent;if(/\d/.test(t)&&/^[\d\s.,+%=\/-]+$/.test(t))x.innerHTML='<bdi dir="ltr">'+x.innerHTML+'</bdi>'});
 document.querySelectorAll('td,figcaption,li,p,.path').forEach(x=>{if(!/[\u0600-\u06ff]/.test(x.textContent)&&/[A-Za-z]/.test(x.textContent)&&x.tagName!=='LI')x.classList.add('ltr')});
 return [...new Set(miss)]},{D,css:fs.readFileSync('ar.css','utf8')});
fs.writeFileSync('ar_missing.json',JSON.stringify(miss,null,1));console.log('texts without Arabic:',miss.length);if(LANG==='units'){await b.close();return}
fs.writeFileSync(HTML,await p.content())}
await p.pdf({path:PDF,format:'A4',printBackground:true,preferCSSPageSize:true,displayHeaderFooter:true,outline:true,tagged:true,headerTemplate:'<span></span>',
footerTemplate:`<div dir="${ar?'rtl':'ltr'}" style="font:8px Segoe UI;color:#7b8794;width:100%;padding:0 13mm;display:flex;justify-content:space-between"><span>${ar?'دليل المتدرب: MAC1 والبوابات':'Trainee guide: Master Portal, Portal and MAC1'}</span><span class="pageNumber"></span></div>`});await b.close()})().catch(e=>{console.error(e.message);process.exit(1)});
