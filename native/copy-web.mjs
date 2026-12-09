// 웹앱(저장소 루트)을 www/ 로 복사하고, CDN 라이브러리를 앱 안에 넣어 인터넷 없이도 열리게 해요.
import {cpSync, mkdirSync, readFileSync, rmSync, writeFileSync} from 'node:fs';
const root = new URL('../', import.meta.url).pathname, www = new URL('./www/', import.meta.url).pathname;
const nm = new URL('./node_modules/', import.meta.url).pathname;
rmSync(www, {recursive: true, force: true});
mkdirSync(www + 'vendor', {recursive: true});
for (const f of ['config.js', 'manifest.webmanifest', 'icon.svg', 'icon-180.png', 'icon-192.png', 'icon-512.png']) cpSync(root + f, www + f);
cpSync(nm + 'leaflet/dist/leaflet.js', www + 'vendor/leaflet.js');
cpSync(nm + 'leaflet/dist/leaflet.css', www + 'vendor/leaflet.css');
cpSync(nm + 'leaflet/dist/images', www + 'vendor/images', {recursive: true});
cpSync(nm + '@supabase/supabase-js/dist/umd/supabase.js', www + 'vendor/supabase.js');
cpSync(nm + 'exifr/dist/full.umd.js', www + 'vendor/exifr.js');
const swap = {
  'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.css': 'vendor/leaflet.css',
  'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js': 'vendor/leaflet.js',
  'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.49.4/dist/umd/supabase.js': 'vendor/supabase.js',
  'https://cdn.jsdelivr.net/npm/exifr@7.1.3/dist/full.umd.js': 'vendor/exifr.js',
};
let html = readFileSync(root + 'index.html', 'utf8');
for (const [a, b] of Object.entries(swap)) {
  if (!html.includes(a)) throw new Error('index.html에서 못 찾음: ' + a);
  html = html.replaceAll(a, b);
}
writeFileSync(www + 'index.html', html);
console.log('www 준비 완료');
