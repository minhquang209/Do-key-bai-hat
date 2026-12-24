#!/bin/bash
# usage: build.sh REV  (e.g. 01)
set -e
REV=$1; SRC=/tmp/kd/index.html; OUT=/mnt/project-files/key-detector/Rev$REV
rm -rf $OUT /tmp/app/src/index.html; mkdir -p $OUT/web-app $OUT/app-windows
DATE=$(TZ=Asia/Ho_Chi_Minh date +%d/%m/%Y)
sed -i -E "s#<span id=\"rev\">Rev[0-9]+</span> · [0-9/]+#<span id=\"rev\">Rev$REV</span> · $DATE#; s#<title>(.*) · Rev[0-9]+</title>#<title>\\1 · Rev$REV</title>#" $SRC
grep -o "Rev$REV</span> · $DATE" $SRC >/dev/null || { echo "REV stamp failed"; exit 1; }
# ---- app (electron) ----
python3 - "$SRC" /tmp/app/src/index.html app <<'PY'
import sys;s=open(sys.argv[1]).read()
s=s.replace("sc.src='https://cdn.jsdelivr.net/npm/lamejs@1.2.1/lame.min.js';","sc.src='lame.min.js';")
s=s.replace("Nghe trực tiếp chỉ chạy khi mở bản tải về (file .html) bằng Chrome hoặc Edge, vì trang xem trong Claude bị chặn micro và thu âm thanh. ","")
if sys.argv[3]=='pwa':
  s=s.replace('<link rel="preconnect"','<link rel="manifest" href="manifest.webmanifest"><link rel="icon" href="icon-192.png"><meta name="theme-color" content="#ff4f3e"><link rel="preconnect"',1)
  s=s.replace('</body>','<script>if("serviceWorker"in navigator)navigator.serviceWorker.register("sw.js").catch(()=>{})</script></body>')
open(sys.argv[2],'w').write(s)
PY
rm -rf /tmp/app/src/ffmpeg && cp -r /tmp/web/ffmpeg /tmp/app/src/ffmpeg
cd /tmp/app && sed -i "s/\"version\":\"[^\"]*\"/\"version\":\"1.0.$((10#$REV))\"/" src/package.json
npx electron-packager src "Do Key Bai Hat" --platform=win32 --arch=x64 --icon=icon.ico --out=dist --overwrite --app-copyright="MQN" --app-version="1.0.$((10#$REV))" >/dev/null
rm -rf dist/DoKeyBaiHat && mv "dist/Do Key Bai Hat-win32-x64" dist/DoKeyBaiHat && rm -f DoKeyBaiHat.zip && (cd dist && zip -qr -9 ../DoKeyBaiHat.zip DoKeyBaiHat)
split -b 24m -d -a 2 DoKeyBaiHat.zip $OUT/app-windows/DoKeyBaiHat.zip.part
PARTS=$(cd $OUT/app-windows && ls DoKeyBaiHat.zip.part* | paste -sd+)
sed "s/^copy \/b .* DoKeyBaiHat.zip >nul/copy \/b $PARTS DoKeyBaiHat.zip >nul/" /mnt/project-files/key-detector/exe/CaiDat.bat > $OUT/app-windows/CaiDat.bat
# ---- pwa ----
python3 - "$SRC" $OUT/web-app/index.html pwa <<'PY'
import sys;s=open(sys.argv[1]).read()
s=s.replace("sc.src='https://cdn.jsdelivr.net/npm/lamejs@1.2.1/lame.min.js';","sc.src='lame.min.js';")
s=s.replace('<link rel="preconnect"','<link rel="manifest" href="manifest.webmanifest"><link rel="icon" href="icon-192.png"><meta name="theme-color" content="#ff4f3e"><link rel="preconnect"',1)
s=s.replace('</body>','<script>if("serviceWorker"in navigator)navigator.serviceWorker.register("sw.js").catch(()=>{})</script></body>')
open(sys.argv[2],'w').write(s)
PY
cp /tmp/app/src/lame.min.js $OUT/web-app/ && cp -r /tmp/web/ffmpeg $OUT/web-app/ffmpeg
python3 -c "
from PIL import Image;im=Image.open('/tmp/app/src/icon.png')
for n in (192,512):im.resize((n,n)).save('$OUT/web-app/icon-%d.png'%n)"
cat > $OUT/web-app/manifest.webmanifest <<J
{"name":"Dò key bài hát · MQN","short_name":"Dò key","description":"Dò key bài hát, đổi tông và chọn tông theo kèn harmonica. Tác giả MQN.","start_url":"./","scope":"./","display":"standalone","background_color":"#ffffff","theme_color":"#ff4f3e","icons":[{"src":"icon-192.png","sizes":"192x192","type":"image/png"},{"src":"icon-512.png","sizes":"512x512","type":"image/png","purpose":"any maskable"}]}
J
cat > $OUT/web-app/sw.js <<J
const C='dokey-rev$REV',F=['./','index.html','lame.min.js','manifest.webmanifest','icon-192.png','icon-512.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(F)));self.skipWaiting()});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x)))));self.clients.claim()});
self.addEventListener('fetch',e=>{if(e.request.method!=='GET')return;e.respondWith(fetch(e.request).then(r=>{if(new URL(e.request.url).origin===location.origin){const cp=r.clone();caches.open(C).then(c=>c.put(e.request,cp))}return r}).catch(()=>caches.match(e.request,{ignoreSearch:true})))});
J
cp $SRC $OUT/Do-key-bai-hat.html
ls -R $OUT
