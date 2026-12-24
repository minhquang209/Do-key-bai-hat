const {app,BrowserWindow,session,desktopCapturer,shell,protocol,net}=require('electron');const path=require('path');const {pathToFileURL}=require('url');
// serve the app from app://local/ so web features (workers, wasm, fetch) behave like on a normal https site
protocol.registerSchemesAsPrivileged([{scheme:'app',privileges:{standard:true,secure:true,supportFetchAPI:true,corsEnabled:true,stream:true}}]);
function create(){const w=new BrowserWindow({width:1280,height:900,title:'Dò key bài hát · MQN · Rev'+String(require('./package.json').version.split('.')[2]).padStart(2,'0'),icon:path.join(__dirname,'icon.png'),autoHideMenuBar:true,webPreferences:{contextIsolation:true}});
w.loadURL('app://local/index.html');
w.webContents.setWindowOpenHandler(({url})=>{if(/^https:/.test(url))shell.openExternal(url);return{action:'deny'}});
w.webContents.on('will-navigate',(e,url)=>{if(!url.startsWith('app:')){e.preventDefault();if(/^https:/.test(url))shell.openExternal(url)}})}
app.whenReady().then(()=>{const s=session.defaultSession;
protocol.handle('app',req=>{const u=new URL(req.url);const rel=decodeURIComponent(u.pathname).replace(/^\/+/,'')||'index.html';const f=path.normalize(path.join(__dirname,rel));if(!f.startsWith(__dirname))return new Response('forbidden',{status:403});return net.fetch(pathToFileURL(f).toString())});
s.setPermissionRequestHandler((wc,perm,cb)=>cb(['media','midi','midiSysex','display-capture','clipboard-sanitized-write'].includes(perm)));
s.setPermissionCheckHandler((wc,perm)=>['media','midi','display-capture'].includes(perm));
// "Nghe âm thanh trên máy": capture all system audio directly, no picker
s.setDisplayMediaRequestHandler((req,cb)=>{desktopCapturer.getSources({types:['screen']}).then(src=>cb({video:src[0],audio:'loopback'})).catch(()=>cb({}))},{useSystemPicker:false});
create();app.on('activate',()=>{if(!BrowserWindow.getAllWindows().length)create()})});
app.on('window-all-closed',()=>app.quit());
