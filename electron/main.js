const {app,BrowserWindow,session,desktopCapturer,shell}=require('electron');const path=require('path');
function create(){const w=new BrowserWindow({width:1280,height:900,title:'Dò key bài hát · MQN',icon:path.join(__dirname,'icon.png'),autoHideMenuBar:true,webPreferences:{contextIsolation:true}});
w.loadFile(path.join(__dirname,'index.html'));
w.webContents.setWindowOpenHandler(({url})=>{if(/^https:/.test(url))shell.openExternal(url);return{action:'deny'}});
w.webContents.on('will-navigate',(e,url)=>{if(!url.startsWith('file:')){e.preventDefault();if(/^https:/.test(url))shell.openExternal(url)}})}
app.whenReady().then(()=>{const s=session.defaultSession;
s.setPermissionRequestHandler((wc,perm,cb)=>cb(['media','midi','midiSysex','display-capture','clipboard-sanitized-write'].includes(perm)));
s.setPermissionCheckHandler((wc,perm)=>['media','midi','display-capture'].includes(perm));
// "Nghe âm thanh trên máy": capture all system audio directly, no picker
s.setDisplayMediaRequestHandler((req,cb)=>{desktopCapturer.getSources({types:['screen']}).then(src=>cb({video:src[0],audio:'loopback'})).catch(()=>cb({}))},{useSystemPicker:false});
create();app.on('activate',()=>{if(!BrowserWindow.getAllWindows().length)create()})});
app.on('window-all-closed',()=>app.quit());
