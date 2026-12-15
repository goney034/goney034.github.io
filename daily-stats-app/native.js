/* Bridges the web APIs the app uses (Notification, share, blob downloads) to Capacitor plugins. Loaded only in the APK build. */
(()=>{const C=window.Capacitor;if(!C||!C.isNativePlatform||!C.isNativePlatform())return;
const LN=C.registerPlugin('LocalNotifications'),FS=C.registerPlugin('Filesystem'),SH=C.registerPlugin('Share');
let perm='default';const set=r=>{perm=r&&r.display==='granted'?'granted':r&&r.display==='denied'?'denied':'default'};
LN.checkPermissions().then(set).catch(()=>{});
class N{constructor(title,o){o=o||{};LN.schedule({notifications:[{id:Math.floor(Math.random()*2e9),title:String(title),body:o.body||''}]}).catch(()=>{});this.close=()=>{}}
 static get permission(){return perm}
 static requestPermission(){return LN.requestPermissions().then(r=>{set(r);return perm})}}
window.Notification=N;
const b64=b=>new Promise((ok,no)=>{const f=new FileReader();f.onload=()=>ok(String(f.result).split(',')[1]);f.onerror=no;f.readAsDataURL(b)});
const save=async(b,name)=>(await FS.writeFile({path:String(name||'file').replace(/[\\/:*?"<>|]/g,'_'),data:await b64(b),directory:'CACHE'})).uri;
const share=async d=>{const o={title:d.title,text:d.text,url:d.url,dialogTitle:d.title};
 if(d.files&&d.files.length){o.files=[];for(const f of d.files)o.files.push(await save(f,f.name))}await SH.share(o)};
const def=(k,v)=>{try{Object.defineProperty(navigator,k,{value:v,configurable:true})}catch(e){}};
def('share',share);def('canShare',()=>true);
const click=HTMLAnchorElement.prototype.click;
HTMLAnchorElement.prototype.click=function(){
 if(this.download&&/^blob:/.test(this.href)){const n=this.download;fetch(this.href).then(r=>r.blob()).then(b=>share({title:n,files:[new File([b],n,{type:b.type})]})).catch(()=>{});return}
 return click.call(this)};
})();
