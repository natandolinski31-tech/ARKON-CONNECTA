const http=require('node:http'),fs=require('node:fs'),path=require('node:path'),{spawn}=require('node:child_process');
const root=__dirname,web=path.join(root,'public'),bin=path.join(root,'bin','nethernet-proxy.exe');let child=null,config=null,log='Gotowy';
const send=(r,s,d,t='application/json; charset=utf-8')=>{r.writeHead(s,{'Content-Type':t,'Cache-Control':'no-store'});r.end(t.startsWith('application/json')?JSON.stringify(d):d)};
const state=()=>({running:!!child&&child.exitCode===null,binaryPresent:fs.existsSync(bin),config,log});
const body=req=>new Promise((ok,no)=>{let b='';req.on('data',x=>{b+=x;if(b.length>8000)no(Error('Za duże żądanie'))});req.on('end',()=>{try{ok(JSON.parse(b||'{}'))}catch{no(Error('Nieprawidłowe dane'))}})});
const server=http.createServer(async(req,res)=>{
 if(req.method==='GET'&&req.url==='/api/status')return send(res,200,state());
 if(req.method==='POST'&&(req.url==='/api/test'||req.url==='/api/connect')){
  try{if(child&&child.exitCode===null)return send(res,409,{error:'Proxy już działa'});if(!fs.existsSync(bin))return send(res,503,{error:'Brak bin/nethernet-proxy.exe. Uruchom setup-proxy.bat.'});
  const b=await body(req),host=String(b.host||'').trim(),port=Number(b.port||19132),https=b.https===true;
  if(!/^[a-zA-Z0-9.-]{1,253}$/.test(host)||!Number.isInteger(port)||port<1||port>65535) return send(res,400,{error:'Sprawdź adres i port.'});
  const cfg=path.join(root,'arkon-config.json');fs.writeFileSync(cfg,JSON.stringify({host,worlds:[{host,port,https,name:String(b.name||host).slice(0,40)}]}));
  const args=['-config',cfg];if(req.url==='/api/test')args.unshift('-check');
  const p=spawn(bin,args,{cwd:root,windowsHide:true});let output='';p.stdout.on('data',x=>output+=x);p.stderr.on('data',x=>output+=x);
  if(req.url==='/api/test'){p.on('close',code=>send(res,code===0?200:400,{ok:code===0,message:output||'Test zakończony',error:code===0?undefined:'Serwer nie przeszedł testu NetherNet'}));p.on('error',e=>send(res,500,{error:e.message}));return;}
  child=p;config={host,port,https};log='Uruchomiono ogłaszanie LAN';p.on('error',e=>{log=e.message;child=null});p.on('close',c=>{log='Proxy zakończyło działanie: '+c;child=null});return send(res,200,state());
  }catch(e){return send(res,400,{error:e.message})}
 }
 if(req.method==='POST'&&req.url==='/api/disconnect'){if(child&&child.exitCode===null)child.kill();child=null;config=null;log='Zatrzymano';return send(res,200,state())}
 if(req.method==='GET'){const name=req.url==='/'?'index.html':req.url.slice(1).split('?')[0],file=path.resolve(web,name);if(!file.startsWith(path.resolve(web)+path.sep))return send(res,403,'Forbidden','text/plain');fs.readFile(file,(e,d)=>e?send(res,404,'Not found','text/plain'):send(res,200,d,file.endsWith('.html')?'text/html; charset=utf-8':file.endsWith('.css')?'text/css; charset=utf-8':'text/javascript; charset=utf-8'));return}
 send(res,404,{error:'Not found'});
});
server.listen(4173,'127.0.0.1',()=>console.log('ARKON CONNECTA: http://127.0.0.1:4173'));
process.on('SIGINT',()=>{if(child)child.kill();server.close(()=>process.exit(0))});