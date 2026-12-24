const {createRequire}=require('module');const path=require('path');const r=createRequire(path.resolve('../../../x.js'));
let pw;try{pw=r('@playwright/test')}catch{pw=r('playwright')}
(async()=>{const b=await pw.chromium.launch();const p=await b.newPage();await p.goto('file:///'+path.resolve(process.argv[2]).replace(/\\/g,'/'));await p.waitForLoadState('load');
const bad=await p.$$eval('img',a=>a.filter(i=>!i.naturalWidth).map(i=>i.src));if(bad.length)throw new Error('missing '+bad);
await p.pdf({path:process.argv[3],format:'A4',printBackground:true,preferCSSPageSize:true,displayHeaderFooter:true,outline:true,tagged:true,headerTemplate:'<span></span>',
footerTemplate:'<div style="font:8px Segoe UI;color:#7b8794;width:100%;padding:0 13mm;display:flex;justify-content:space-between"><span>Trainee guide: Master Portal, Portal and MAC1</span><span class="pageNumber"></span></div>'});await b.close()})().catch(e=>{console.error(e.message);process.exit(1)});
