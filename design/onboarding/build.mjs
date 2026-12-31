/* Packs design/onboarding/src into one offline file: assets/onboarding/onboarding.html
   Run:  cd design/onboarding && npm install && npm run build */
import { readFileSync as read, writeFileSync as write } from 'node:fs';
import { transformSync } from 'esbuild';
import { fileURLToPath } from 'node:url';
const here = f => fileURLToPath(new URL(f, import.meta.url));
let html = read(here('./src/index.html'), 'utf8');
const files = [...html.matchAll(/<script src="([^"]+)"><\/script>\n?/g)].map(m => m[1]);
/* one scope for all files, so names can be shortened */
let js = transformSync(files.map(f => read(here('./src/' + f), 'utf8')).join('\n;\n'), { loader: 'js', format: 'iife', minify: true, target: 'es2021', legalComments: 'none' }).code.trim();
if (/<\/script/i.test(js)) js = js.replace(/<\/script/gi, '<\\/script');
let css = read(here('./src/style.css'), 'utf8').replace(/url\(([\w-]+\.woff2)\)/g, (_, f) => `url(data:font/woff2;base64,${read(here('./src/' + f)).toString('base64')})`);
css = transformSync(css, { loader: 'css', minifyWhitespace: true, legalComments: 'none' }).code.trim();
const csp = "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data: blob:; font-src data:; media-src data: blob:; connect-src data:; base-uri 'none'; form-action 'none'";
html = html.replace(/<script src="[^"]+"><\/script>\n?/g, '').replace('<link rel="stylesheet" href="style.css">', () => `<meta http-equiv="Content-Security-Policy" content="${csp}">\n<style>${css}</style>`).replace('</body>', () => `<script>${js}</script>\n</body>`).replace(/\n\s+/g, '\n');
write(here('../../assets/onboarding/onboarding.html'), html);
console.log(`assets/onboarding/onboarding.html  ${(html.length / 1024).toFixed(0)} KB`);
