import test from 'node:test'
import assert from 'node:assert/strict'
import {select} from '../bench/preview.mjs'

const file='D:/review/place-preview.rbxlx'
const live={title:file+' - Roblox Studio',opening:true}
test('reuse a matching local preview without another launch',()=>{
  assert.equal(select([live],file.toUpperCase()),'reuse')
  assert.equal(select([{title:'Different - Roblox Studio'}],file),'launch')
})
test('do not launch through ambiguity, startup or dirty state',()=>{
  assert.throws(()=>select([live,live],file))
  assert.throws(()=>select([{opening:true,title:'Studio'}],file))
  assert.throws(()=>select([{title:'*'+live.title}],file))
})

import {EventEmitter} from 'node:events'
import {PassThrough} from 'node:stream'
import {eligible,session} from '../bench/preview.mjs'

test('only live, bound editor with exact path is eligible',()=>{
  const child={pid:10,exitCode:null,signalCode:null}
  const row={...live,id:10,hwnd:22}
  assert.ok(eligible(child,row,file))
  for(const change of [{id:11},{opening:false},{hwnd:0},{title:'Save'},{title:'*'+live.title}])
    assert.ok(!eligible(child,{...row,...change},file))
  assert.ok(!eligible({...child,exitCode:0},row,file))
})
for(const reason of ['end','exit','disconnect','deadline','SIGINT','SIGBREAK','SIGHUP','SIGTERM']){
  test('bounded session: '+reason,async()=>{
    const child=new EventEmitter(), signals=new EventEmitter(), input=new PassThrough()
    const done=session(child,input,signals,reason==='deadline'?5:1000)
    if(reason==='end'){ input.write('send\nen'); input.write('d\r\n') }
    else if(reason==='exit') child.emit('exit',0)
    else if(reason==='disconnect') input.end()
    else signals.emit(reason)
    assert.equal(await done,reason)
    assert.deepEqual(signals.eventNames(),[])
    assert.deepEqual(child.eventNames(),[])
    assert.equal(input.listenerCount('data'),0)
  })
}
