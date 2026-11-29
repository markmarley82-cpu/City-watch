// Exact source alpha, loaded only where an actor actually tests a cutaway.
// A full RGBA copy of every city painting is unnecessary for point queries.
export function createAlphaCache({createCanvas=()=>document.createElement('canvas'),tileSize=64,maxTiles=512}={}){
 const sources=new WeakMap(),tiles=new Map();let surface=null,context=null,next=0,hits=0,misses=0;
 // Phones (Mark, 29 Nov 2026): getImageData took 250-900 ms per tile on iPhone. There the outline is
 // read by a background worker at quarter size instead; until it arrives a point counts as uncovered,
 // so people are never hidden by a guess (the worst case is a building fading a moment late). ?alphaworker=0 / =1 overrides.
 const query=typeof location!=='undefined'?new URLSearchParams(location.search):new URLSearchParams(),agent=globalThis.navigator;
 const phone=/iPhone|iPad|iPod/.test(agent?.userAgent||'')||(agent?.platform==='MacIntel'&&agent?.maxTouchPoints>1)||!!(agent?.deviceMemory&&agent.deviceMemory<=4)||query.has('low-memory');
 const useWorker=query.get('alphaworker')==='1'||(query.get('alphaworker')!=='0'&&phone&&typeof Worker==='function');
 let worker=null,workerFailed=false,nextJob=0,workerJobs=0,workerDone=0,workerErrors=0;const jobs=new Map();
 function startWorker(){if(worker||workerFailed)return worker;try{worker=new Worker(new URL('./city-alpha-worker.js?v=1',import.meta.url));worker.onmessage=e=>{const job=jobs.get(e.data.id);jobs.delete(e.data.id);if(!job)return;if(e.data.error){workerErrors++;job.state='failed';}else{workerDone++;job.alpha=e.data.alpha;job.state='ready';}};worker.onerror=()=>{workerFailed=true;};}catch{workerFailed=true;worker=null;}return worker;}
 function sourceURL(image){const raw=image?.cwPath||image?.cwOriginalSource||image?.currentSrc||image?.src;if(!raw||typeof raw!=='string'||raw.startsWith('blob:')||raw.startsWith('data:'))return null;try{return new URL(raw,globalThis.document?.baseURI||location.href).href;}catch{return null;}}
 function workerHandle(image){
  const width=image.width,height=image.height,w=Math.max(1,Math.ceil(width/4)),h=Math.max(1,Math.ceil(height/4)),job={state:'idle',alpha:null};
  const request=()=>{if(job.state!=='idle')return;const url=sourceURL(image),wk=url&&startWorker();if(!wk){job.state='failed';return;}const id=nextJob++;job.state='pending';jobs.set(id,job);workerJobs++;wk.postMessage({id,url,width:w,height:h});};
  // ceil(width/4) is not always exactly quarter size. Use the actual resize
  // ratios for both point samples and every alpha cell touched by a rectangle.
  const sx=w/width,sy=h/height;
  const at=(x,y)=>job.alpha[Math.min(h-1,Math.floor(y*sy))*w+Math.min(w-1,Math.floor(x*sx))];
  return {sample(x,y){x=Math.floor(x);y=Math.floor(y);if(x<0||y<0||x>=width||y>=height)return 0;if(job.state==='ready'){hits++;return at(x,y)/255;}misses++;request();return 0;},
   coversCachedOpaqueRect(left,top,right,bottom){
    if(job.state!=='ready'||![left,top,right,bottom].every(Number.isFinite)||left<0||top<0||right>width||bottom>height||right<=left||bottom<=top)return false;
    const x0=Math.floor(left*sx),x1=Math.min(w,Math.ceil(right*sx)),y0=Math.floor(top*sy),y1=Math.min(h,Math.ceil(bottom*sy));
    for(let y=y0;y<y1;y++)for(let x=x0;x<x1;x++)if(job.alpha[y*w+x]!==255)return false;
    return true;
   }};
 }
 function pixels(image){
  if(sources.has(image))return sources.get(image);
  if(useWorker){const handle=workerHandle(image);sources.set(image,handle);return handle;}
  const id=next++,width=image.width,height=image.height;
  const handle={sample(x,y){
   x=Math.floor(x);y=Math.floor(y);if(x<0||y<0||x>=width||y>=height)return 0;
   const tx=Math.floor(x/tileSize)*tileSize,ty=Math.floor(y/tileSize)*tileSize,key=id+':'+tx+':'+ty;
   let a=tiles.get(key);
   if(a){hits++;tiles.delete(key);tiles.set(key,a);}else{
    misses++;if(!surface){surface=createCanvas();surface.width=surface.height=tileSize;context=surface.getContext('2d',{willReadFrequently:true});}
    const w=Math.min(tileSize,width-tx),h=Math.min(tileSize,height-ty);
    context.clearRect(0,0,tileSize,tileSize);context.drawImage(image,tx,ty,w,h,0,0,w,h);
    const rgba=context.getImageData(0,0,tileSize,tileSize).data,data=new Uint8Array(tileSize*tileSize);
    let opaque=true;
    for(let i=0;i<data.length;i++){data[i]=rgba[i*4+3];if(data[i]!==255)opaque=false;}
    a={data,opaque};tiles.set(key,a);
    while(tiles.size>maxTiles)tiles.delete(tiles.keys().next().value);
   }
   return a.data[(y-ty)*tileSize+x-tx]/255;
  },coversCachedOpaqueRect(left,top,right,bottom){
   // Only use alpha already read for cutaways. A cache miss leaves the actor
   // drawable and never causes a canvas readback during resident culling.
   if(left<0||top<0||right>width||bottom>height||right<=left||bottom<=top)return false;
   for(let y=Math.floor(top/tileSize)*tileSize;y<bottom;y+=tileSize)
    for(let x=Math.floor(left/tileSize)*tileSize;x<right;x+=tileSize)
     if(!tiles.get(id+':'+x+':'+y)?.opaque)return false;
   return true;
  }};sources.set(image,handle);return handle;
 }
 return {pixels,report:()=>({tiles:tiles.size,maxTiles,hits,misses,bytes:tiles.size*tileSize*tileSize,fullImageCopies:0,worker:useWorker,workerJobs,workerDone,workerErrors,workerFailed}),dispose(){tiles.clear();if(surface)surface.width=surface.height=1;surface=context=null;}};
}
