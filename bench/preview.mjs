// Local XML previews only. No publish, save decision or process termination.
import {execFileSync, spawn} from 'node:child_process'
import {once} from 'node:events'
import {createHash} from 'node:crypto'
import {readFileSync, realpathSync, writeFileSync, existsSync} from 'node:fs'
import {basename,resolve} from 'node:path'
import {pathToFileURL} from 'node:url'
import assert from 'node:assert/strict'

export function select(rows, file) {
  const matches = rows.filter(row => row.title.toLowerCase() === (file+' - Roblox Studio').toLowerCase())
  if (matches.length > 1) throw Error('Ambiguous preview')
  if (matches.length === 1) return 'reuse'
  if (rows.some(row => row.opening || row.title.toLowerCase().includes(file.toLowerCase())))
    throw Error('Inspect existing launch or edits first')
  return 'launch'
}

export function galleryOnly(source,bytes) {
  assert.equal(basename(source),'Jinglianshan.rbxlx')
  for(const marker of ['Build Jinglianshan ', 'BridgeLab','Exhibits','Catalogue','PeakCourt'])
    assert(bytes.includes(marker),'Expected the verified gallery')
}

async function preview(reader, exe, source, digest) {
  const git = (...args) => execFileSync('git',['-C',reader,...args],{encoding:'utf8'}).trim()
  const pin = JSON.parse(readFileSync(new URL('../.heaven/toolbox-subscriptions.json',import.meta.url)))
  const module = 'tools/terminal-hygiene/task-surfaces.mjs'
  assert.equal(git('rev-parse','HEAD'),pin.toolboxRevision)
  assert.equal(git('status','--porcelain'), '')
  assert.equal(git('hash-object',module),git('rev-parse','HEAD:'+module))
  const {withTaskSurfaces} = await import(pathToFileURL(resolve(reader,module)))
  const bytes = readFileSync(source)
  assert.equal(createHash('sha256').update(bytes).digest('hex'),digest.toLowerCase())
  galleryOnly(realpathSync(source),bytes)
  const file = realpathSync(source).slice(0,-6)+'-preview.rbxlx'
  const query = script => execFileSync('pwsh.exe',['-NoProfile','-NonInteractive','-Command',
    "$ErrorActionPreference='Stop';"+script],{windowsHide:true,encoding:'utf8',
    env:{...process.env,STUDIO_EXE:exe,STUDIO_FILE:file}}).trim()
  const observe = () => ({complete:true,items:JSON.parse(query(`
    $items=@(Get-CimInstance Win32_Process -Filter "Name='RobloxStudioBeta.exe'" | ForEach-Object {
      if(!$_.CommandLine){throw 'Incomplete inventory'}
      $w=Get-Process -Id $_.ProcessId
      [pscustomobject]@{kind='window'; provider='RobloxStudioBeta'; id=$w.Id; title=$w.MainWindowTitle
        opening=$_.CommandLine.Replace('/','\\').ToLowerInvariant().Contains($env:STUDIO_FILE.ToLowerInvariant())}
    })
    ConvertTo-Json -InputObject $items -Compress`))})
  if(select(observe().items,file)==='reuse'){
    assert(readFileSync(file).equals(bytes),'Preview changed. Review before reuse.')
    console.log('Existing preview. Confirm live contents before reuse. No close authority.')
    return
  }
  query(`
    $sig=Get-AuthenticodeSignature -LiteralPath $env:STUDIO_EXE
    if($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notlike 'CN=Roblox Corporation,*' -or
       (Split-Path $env:STUDIO_EXE -Leaf) -ne 'RobloxStudioBeta.exe'){throw 'Check Studio installation'}`)
  // Exclusive creation prevents races and protects previous saved edits.
  if(existsSync(file)) throw Error('Retained preview. Reconcile it or use a new output directory.')
  writeFileSync(file,bytes,{flag:'wx'})
  await withTaskSurfaces({observe, decide:()=> 'hold', report:counts=>{
    console.log(counts)
    assert.equal(counts.gone,1)
  }},async track=>{
    const child=spawn(realpathSync(exe),['--task','EditFile','--localPlaceFile',file],{stdio:'ignore'})
    const ended=once(child,'exit')
    if(!child.pid) await ended
    track({kind:'window',provider:'RobloxStudioBeta',id:child.pid},child)
    console.log('Tracked. Check the exact file in Studio. Close through the editor after use and review any prompt.')
    const [code]=await ended
    assert.equal(code,0)
    assert.equal(observe().items.some(row=>row.id===child.pid || row.opening),false)
    assert(readFileSync(source).equals(bytes),'Frozen source changed.')
    console.log('Source intact. Retained preview digest',createHash('sha256').update(readFileSync(file)).digest('hex'))
  })
}
if(process.argv[1] && pathToFileURL(process.argv[1]).href===import.meta.url)
  await preview(...process.argv.slice(2))
