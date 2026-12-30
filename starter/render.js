// node render.js [t1,t2,...]  renders all frames, or only the given times
const {spawn}=require('child_process'),fs=require('fs'),os=require('os'),path=require('path');
const D=__dirname,prof=fs.mkdtempSync(path.join(os.tmpdir(),'rend-')),w=m=>new Promise(r=>setTimeout(r,m));
// CHROME=/path/to/chrome when it is not found automatically
const bin=process.env.CHROME||['/usr/bin/chromium','/usr/bin/chromium-browser','/usr/bin/google-chrome','/opt/pw-browsers/chromium','/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'].find(p=>fs.existsSync(p))||'chromium';
const c=spawn(bin,['--headless=new','--allow-file-access-from-files','--remote-debugging-port=9388','--user-data-dir='+prof,'about:blank'],{stdio:'ignore'});
async function page(){const t=await (await fetch('http://127.0.0.1:9388/json/new?'+encodeURIComponent('file://'+D+'/overlay.html'),{method:'PUT'})).json();
 const ws=new WebSocket(t.webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);let n=0,p={};ws.onmessage=e=>{const d=JSON.parse(e.data);if(d.id){p[d.id](d);delete p[d.id]}};
 const s=(method,params={})=>new Promise((r,j)=>{p[++n]=d=>d.error?j(new Error(method+d.error.message)):r(d.result);ws.send(JSON.stringify({id:n,method,params}))});
 await s('Emulation.setDeviceMetricsOverride',{width:1080,height:1920,deviceScaleFactor:1,mobile:false});await s('Emulation.setDefaultBackgroundColorOverride',{color:{r:0,g:0,b:0,a:0}});
 await w(500);const ok=await s('Runtime.evaluate',{expression:'Promise.all([["R","ق"],["H","ق"],["A","ﷺ"]].map(([f,c])=>document.fonts.load("50px "+f,c))).then(a=>a.every(f=>f.length)?1:0)',awaitPromise:true});if(ok.result.value!==1)throw new Error('font not loaded');const k=await s('Runtime.evaluate',{expression:'seek(0);document.getElementById("page").style.transform="none";fit()'});if(k.exceptionDetails)throw new Error(JSON.stringify(k.exceptionDetails));if(!global.K)console.log('text scale',global.K=k.result.value);
 return async(t,out)=>{const r=await s('Runtime.evaluate',{expression:`seek(${t})`});if(r.exceptionDetails)throw new Error(JSON.stringify(r.exceptionDetails));fs.writeFileSync(out,Buffer.from((await s('Page.captureScreenshot',{format:'png',optimizeForSpeed:true})).data,'base64'))}}
(async()=>{for(let i=0;i<40;i++){try{await fetch('http://127.0.0.1:9388/json/version');break}catch{await w(250)}}
 const jobs=process.argv[2]?process.argv[2].split(',').map((t,i)=>[+t,`${D}/test${i}.png`]):Array.from({length:+process.env.END_FRAME||0},(_,i)=>[i/30,`${D}/frames/${String(i).padStart(4,'0')}.png`]).slice(+process.env.FROM||+process.env.START_FRAME||0,+process.env.TO||undefined);
 let k=0;await Promise.all(Array.from({length:process.argv[2]?1:3},async()=>{const shot=await page();while(k<jobs.length){const j=jobs[k++];await shot(...j)}}))
})().catch(e=>{console.error(e);process.exitCode=1}).finally(()=>{c.kill();setTimeout(()=>fs.rmSync(prof,{recursive:true,force:true}),800)});
