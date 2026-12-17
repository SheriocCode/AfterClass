// Run a local, self-contained editorial page under its normal content policy.
// Browser state, the test copy and all temporary files stay under .test.
import {writeFileSync,existsSync,mkdirSync} from 'node:fs'
import {spawnSync} from 'node:child_process'
import {fileURLToPath,pathToFileURL} from 'node:url'
import {resolve} from 'node:path'
import assert from 'node:assert/strict'

export const root=fileURLToPath(new URL('../',import.meta.url))
const browser = [
  process.env.AFTERCLASS_TEST_BROWSER,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  '/usr/bin/chromium', '/usr/bin/google-chrome'
].find(p=>p && existsSync(p))
assert.ok(browser,'Set AFTERCLASS_TEST_BROWSER to a local Chromium executable')
const local = resolve(root,'.test')
mkdirSync(local,{recursive:true})

export function review(name,html,exercise,success,sizes){
 const page=resolve(local,'check-'+name+'.html')
 const mark='<pre id="check-done">'
 writeFileSync(page,html.replace('</body>',()=>'<script>('+exercise.toString()+')()<\/script></body>'))
 for(const size of sizes){
  const check=spawnSync(browser,['--headless','--no-first-run','--no-default-browser-check',
    '--disable-sync','--disable-extensions','--disable-gpu','--disable-background-networking',
    '--user-data-dir='+resolve(local,name+'-test-profile'),'--window-size='+size,'--dump-dom',pathToFileURL(page).href],
    {cwd:local,encoding:'utf8',windowsHide:true,maxBuffer:5242880,timeout:45000})
  assert.equal(check.status,0,String(check.error||check.stderr).slice(-512))
  const value=(check.stdout.split(mark)[1]||'').split('</pre>')[0]
  assert.match(value,success,value||'Check did not run')
  console.log(value)
 }
}
