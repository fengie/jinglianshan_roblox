// Local XML previews only. No publish, save decision or process termination.
import {execFileSync, spawn} from 'node:child_process'
import {once} from 'node:events'
import {setTimeout as delay} from 'node:timers/promises'
import {createHash} from 'node:crypto'
import {readFileSync, realpathSync, writeFileSync, existsSync} from 'node:fs'
import {resolve} from 'node:path'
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

export function eligible(child,row,file) {
  return child.exitCode===null && child.signalCode===null && row.id===child.pid &&
    row.opening && row.hwnd && row.title.toLowerCase()===(file+' - Roblox Studio').toLowerCase()
}

// Never restore authority from a PID, a title or a retained file.
export function session(child,input,signals,ms) {
  return new Promise((resolve,reject)=>{
    const listeners=[]
    const timer=setTimeout(()=>finish('deadline'),ms)
    function finish(reason) {
      clearTimeout(timer)
      for(const [target,event,fn] of listeners) target.off(event,fn)
      input.pause()
      if(reason instanceof Error) reject(reason)
      else resolve(reason)
    }
    function listen(target,event,fn) {
      target.on(event,fn)
      listeners.push([target,event,fn])
    }
    for(const signal of ['SIGINT','SIGBREAK','SIGHUP','SIGTERM'])
      listen(signals,signal,()=>finish(signal))
    listen(child,'error',finish)
    listen(child,'exit',()=>finish('exit'))
    listen(input,'end',()=>finish('disconnect'))
    listen(input,'error',finish)
    let line=''
    listen(input,'data',chunk=>{
      line=(line+chunk).slice(-256)
      if(/(^|\n)end\r?\n/.test(line)) finish('end')
    })
    if(input.readableEnded || input.destroyed) finish('disconnect')
  })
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
  assert.match(source,/\.rbxlx$/i)
  const file = realpathSync(source).slice(0,-6)+'-preview.rbxlx'
  const query = script => execFileSync('pwsh.exe',['-NoProfile','-NonInteractive','-Command',
    "$ErrorActionPreference='Stop';"+script],{timeout:10000,windowsHide:true,encoding:'utf8',
    env:{...process.env,STUDIO_EXE:exe,STUDIO_FILE:file}}).trim()
  const observe = () => ({complete:true,items:JSON.parse(query(`
    $items=@(Get-CimInstance Win32_Process -Filter "Name='RobloxStudioBeta.exe'" | ForEach-Object {
      if(!$_.CommandLine){throw 'Incomplete inventory'}
      $w=Get-Process -Id $_.ProcessId
      [pscustomobject]@{kind='window'; provider='RobloxStudioBeta'; id=$w.Id; title=$w.MainWindowTitle; hwnd=$w.MainWindowHandle.ToInt64(); born=$w.StartTime.ToFileTimeUtc().ToString()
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
  let child, result, reason
  const unchanged=()=>readFileSync(file).equals(bytes) && readFileSync(source).equals(bytes)
  try {
    await withTaskSurfaces({
      observe,
      decide:(handle,row)=>eligible(handle,row,file) && unchanged() ? 'close' : 'hold',
      async close(handle,row) {
        const inventory=observe().items
        const now=inventory.find(item=>item.id===handle.pid)
        if(!now || !eligible(handle,now,file) || now.born!==row.born || now.hwnd!==row.hwnd ||
           inventory.filter(item=>item.opening).length!==1 || !unchanged()) return
        // CloseMainWindow declines disabled modal owners. Never answer a prompt.
        console.log(query(`
          $w=Get-Process -Id ${handle.pid}
          if($w.StartTime.ToFileTimeUtc().ToString() -ne '${row.born}' -or
             $w.Path -ne $env:STUDIO_EXE -or $w.MainWindowHandle.ToInt64() -ne ${row.hwnd} -or
             $w.MainWindowTitle -ne ($env:STUDIO_FILE+' - Roblox Studio') -or
             !$w.Responding -or !$w.CloseMainWindow()){throw 'Window changed or unavailable'}
          if($w.WaitForExit(6000)){'Exited'}else{'Inspect Studio prompt. No further request.'}`))
      },
      report(counts){result=counts;console.log(counts)}
    },async track=>{
      child=spawn(realpathSync(exe),['--task','EditFile','--localPlaceFile',file],{stdio:'ignore'})
      const done=session(child,process.stdin,process,30*60*1000)
      if(child.pid) track({kind:'window',provider:'RobloxStudioBeta',id:child.pid},child)
      console.log('Tracked. End Play, then type end and Enter. Review prompts in Studio.')
      reason=await done
      console.log('Review ended:',reason)
      // A disconnect can race initial window creation. Never close a launcher.
      const deadline=Date.now()+30000
      while(child.exitCode===null && Date.now()<deadline){
        const row=observe().items.find(item=>item.id===child.pid)
        if(row && eligible(child,row,file)) break
        if(row?.hwnd && row.title.includes('.rbxlx')) break
        await delay(750)
      }
    })
    assert.equal(result.gone,1,'Review retained Studio window and any save prompt. No retry.')
    assert.equal(observe().items.some(row=>row.id===child.pid || row.opening),false)
    // The synchronous inventory can finish before Node dispatches exit.
    if(child.exitCode===null && child.signalCode===null)
      await once(child,'exit',{signal:AbortSignal.timeout(3000)})
    assert.equal(child.exitCode,0,'Verify Studio exit separately')
    assert(readFileSync(source).equals(bytes),'Frozen source changed.')
    console.log('Source intact. Retained preview digest',createHash('sha256').update(readFileSync(file)).digest('hex'))
  } finally {
    child?.unref()
  }
}
if(process.argv[1] && pathToFileURL(process.argv[1]).href===import.meta.url)
  await preview(...process.argv.slice(2))
