// Matchday HQ service worker: app shell cached for offline/instant start, data always fetched fresh when online.
const SHELL='mhq-shell-v104';
const FILES=['./','index.html','config.js','manifest.webmanifest','icons/icon-192.png','icons/icon-512.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(SHELL).then(c=>c.addAll(FILES)).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==SHELL&&k!=='mhq-data').map(k=>caches.delete(k)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{
  const u=new URL(e.request.url);
  if(u.origin!==location.origin||e.request.method!=='GET')return;
  if(u.pathname.endsWith('data.json')){
    e.respondWith(fetch(e.request).then(r=>{const c=r.clone();caches.open('mhq-data').then(x=>x.put('data.json',c));return r}).catch(()=>caches.open('mhq-data').then(x=>x.match('data.json'))));
    return;
  }
  // always check GitHub for a newer copy (skips the browser's 10-minute cache), fall back to the saved copy offline
  const fresh=e.request.mode==='navigate'?fetch(u.href,{cache:'no-cache',credentials:'same-origin'}):fetch(e.request,{cache:'no-cache'});
  e.respondWith(fresh.then(r=>{if(r.ok){const c=r.clone();caches.open(SHELL).then(x=>x.put(e.request,c))}return r}).catch(()=>caches.match(e.request).then(m=>m||caches.match('index.html'))));
});
