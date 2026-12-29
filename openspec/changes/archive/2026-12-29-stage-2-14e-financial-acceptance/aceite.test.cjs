const gate=require('./aceite.cjs'),test=require('node:test'),assert=require('node:assert/strict')
const a={scope:'instrument',id:'A',month:'2025-01',available:true}
const b={...a,month:'2025-02'}
const ctx={blocked:new Set(),release:'G',reconciled:'G',proofs:new Set([a,b].map(p=>JSON.stringify(['G',p.scope,p.id,p.month])))}
test('revision must match and evidence cannot follow a rollback',()=>{
 assert.equal(gate([a,b],ctx),'eligible')
 assert.equal(gate([a,b],{...ctx,reconciled:'F'}),'version')
 assert.equal(gate([a,b],{...ctx,release:'F',reconciled:'F'}),'unverified')
})
test('missing lot blocks whole instrument',()=>{
 assert.equal(gate([a,b],{...ctx,blocked:new Set(['A'])}),'lot')
})
test('no partial window or benchmark',()=>{
 assert.equal(gate([],ctx),'empty')
 assert.equal(gate([a,{...b,id:'B'}],ctx),'scope')
 assert.equal(gate([a,{...b,month:'2025-03'}],ctx),'discontinuous')
 assert.equal(gate([a,{...b,gap:'missing_close'}],ctx),'gap')
 assert.equal(gate([a,b],{...ctx,proofs:new Set()}),'unverified')
})
