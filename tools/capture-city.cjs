// Records the browser game's city scenery around a set of camera positions:
// every image drawn on #city-scene with the camera transform (people excluded),
// with its world-pixel rectangle, plus the ground cache. Writes $CAPTURE_DIR (default ./capture).
//   node tools/capture-city.cjs 126,132,30,10   (centre cell x,y, radius, step)
// Then: node tools/capture-city-world.cjs; python3 tools/godot-city-convert.py capture dist godot <name>
const fs=require('node:fs'),path=require('node:path'),http=require('node:http'),crypto=require('node:crypto');
const {chromium}=require('playwright');
const root=require('path').resolve(__dirname,'../dist'),OUT=process.env.CAPTURE_DIR||'capture';
const [cx,cy,radius,step]=(process.argv[2]||'126,132,22,8').split(',').map(Number);
const mime={'.html':'text/html','.js':'application/javascript','.mjs':'application/javascript','.css':'text/css','.json':'application/json','.png':'image/png','.webp':'image/webp','.svg':'image/svg+xml','.jpg':'image/jpeg','.jpeg':'image/jpeg','.woff2':'font/woff2','.mp3':'audio/mpeg','.avif':'image/avif'};
const server=http.createServer((req,res)=>{const u=new URL(req.url,'http://x');if(!u.pathname.startsWith('/City-watch/')){res.writeHead(404);return res.end();}const file=path.resolve(root,decodeURIComponent(u.pathname.slice(12))||'index.html');if(!file.startsWith(root)||!fs.existsSync(file)||fs.statSync(file).isDirectory()){res.writeHead(404);return res.end();}res.setHeader('Content-Type',mime[path.extname(file)]||'application/octet-stream');fs.createReadStream(file).pipe(res);});
(async()=>{fs.mkdirSync(OUT+'/img',{recursive:true});
await new Promise(r=>server.listen(0,'127.0.0.1',r));const base='http://127.0.0.1:'+server.address().port+'/City-watch/';
const browser=await chromium.launch({executablePath:'/usr/bin/google-chrome'});
try{const ctx=await browser.newContext({viewport:{width:1920,height:1080}});const page=await ctx.newPage();
await page.goto(base+'index.html?lighting-preview=day&lite=1',{waitUntil:'domcontentloaded'});await page.waitForFunction(()=>['ready','failed'].includes(document.body.dataset.cityBoot),null,{timeout:240000});
await page.locator('#character-studio[open]').waitFor({timeout:60000});await page.locator('#character-apply').click();await page.locator('#cw-oath-name').fill('QA');await page.locator('.cw-oath-submit').click();await page.waitForTimeout(3000);
for(const n of ['Start patrol','Continue','Close','OK']){const b=page.getByRole('button',{name:n,exact:true});if(await b.count()&&await b.first().isVisible()){await b.first().click();await page.waitForTimeout(800);}}
// Install the recorder once.
await page.evaluate(()=>{
 const cv=document.getElementById('city-scene'),proto=CanvasRenderingContext2D.prototype,od=proto.drawImage;
 const ids=new WeakMap();let nextId=1;window.__rec={on:false,draws:[],sources:{}};
 const thumb=document.createElement('canvas');thumb.width=thumb.height=24;const tg=thumb.getContext('2d',{willReadFrequently:true});
 proto.drawImage=function(...a){
  const R=window.__rec;
  if(R.on&&this.canvas===cv){
   const t=this.getTransform();
   const camera=t.a===1&&t.d===1&&!t.b&&!t.c&&(t.e!==0||t.f!==0);
   const st=(new Error().stack||'');
   const person=/cw-character-runtime|cw-drawn-characters|cw-recruit-art|cw-dibbler|cw-race|street-life|people/.test(st);
   if(camera&&!person){
    const s=a[0];let key,kind;
    if(s.src){key='url:'+s.src.replace(/^https?:\/\/[^/]+\/City-watch\//,'').replace(/\?.*$/,'');kind='url';}
    else{const W=s.width,H=s.height;tg.clearRect(0,0,24,24);od.call(tg,s,0,0,24,24);const d=tg.getImageData(0,0,24,24).data;let h=2166136261;for(let i=0;i<d.length;i+=1){h=Math.imul(h^d[i],16777619);}
      key='px:'+W+'x'+H+':'+(h>>>0).toString(16);kind=/city-ground-cache/.test(st)?'ground':'canvas';
      if(!R.sources[key]){const c=document.createElement('canvas');c.width=W;c.height=H;c.getContext('2d').drawImage(s,0,0);R.sources[key]={data:c.toDataURL('image/webp',0.95),w:W,h:H,kind};}}
    let sx=0,sy=0,sw=s.width,sh=s.height,dx,dy,dw,dh;
    if(a.length===3){[dx,dy]=[a[1],a[2]];dw=sw;dh=sh;}else if(a.length===5){[dx,dy,dw,dh]=a.slice(1);}else{[sx,sy,sw,sh,dx,dy,dw,dh]=a.slice(1);}
    R.draws.push({key,kind,src:[sx,sy,sw,sh],dst:[dx,dy,dw,dh],alpha:this.globalAlpha,order:R.draws.length});
   }
  }
  return od.apply(this,a);
 };
});
const cells=await page.evaluate(([cx,cy,radius,step])=>{const w=window.CWP21City.world,out=[];
 for(let y=cy-radius;y<=cy+radius;y+=step)for(let x=cx-radius;x<=cx+radius;x+=step){let best=null,bd=1e9;
  for(const [k,v] of w.members){const [a,b]=k.split(',').map(Number);const d=Math.abs(a-x)+Math.abs(b-y);if(d<bd&&d<=step){bd=d;best=[a,b,[...v][0]];}}
  if(best)out.push(best);}
 return out;},[cx,cy,radius,step]);
console.log('camera stops',cells.length);
const all=[];const sources={};
for(const c of cells){
 await page.evaluate(c=>window.CWP21City.restore(c),c);await page.waitForTimeout(2200);
 const res=await page.evaluate(async()=>{const R=window.__rec;R.draws=[];R.sources={};R.on=true;await new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)));await new Promise(r=>setTimeout(r,120));R.on=false;return {draws:R.draws,sources:R.sources};});
 all.push({at:c,draws:res.draws});
 for(const [k,v] of Object.entries(res.sources)){if(!sources[k]){sources[k]=v;}}
 process.stdout.write('.');
}
// Save canvas sources as files; url sources are copied from dist.
const files={};let n=0;
for(const [k,v] of Object.entries(sources)){const name=v.kind+'-'+crypto.createHash('sha1').update(k).digest('hex').slice(0,12)+'.webp';fs.writeFileSync(OUT+'/img/'+name,Buffer.from(v.data.split(',')[1],'base64'));files[k]={file:'img/'+name,w:v.w,h:v.h,kind:v.kind};n++;}
fs.writeFileSync(OUT+'/frames.json',JSON.stringify({files,frames:all}));
console.log('\nsources saved',n,'frames',all.length,'draws',all.reduce((s,f)=>s+f.draws.length,0));
}finally{await browser.close();server.close();}})();
