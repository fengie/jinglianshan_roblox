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
