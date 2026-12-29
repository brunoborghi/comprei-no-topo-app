const test = require('node:test');
const assert = require('node:assert/strict');
const avaliar = require('./aceite.cjs');
const base = require('./oraculo.json');
const escopo = {produto:'12', versao:base.versao, plataforma:'API', variante:'local'};
const ok = {...escopo, reconciliado:true, isolado:true, custoMedido:true, reversaoTestada:true,
  recibosPreservados:true, cobertura:true, despesaNova:false, dependencias:true,
  evidencia:'teste-sintetico', recuperacao:'somente leitura', responsavel:'teste', aprovado:true};
const estado = changes => avaliar(escopo,{...ok,...changes}).estado;

for (const campo of ['reconciliado','isolado','reversaoTestada','recibosPreservados','cobertura','custoMedido']) {
  test('Bloqueia falha de '+campo, () => {
    assert.equal(estado({[campo]:false}),'Bloqueado');
    assert.equal(estado({[campo]:null}),'Impedido');
  });
}
test('Custo adicional exige autorização explícita', () => {
  assert.equal(estado({despesaNova:true}),'Bloqueado');
  assert.equal(estado({despesaNova:true,autorizada:true}),'Aprovado');
});
test('Não herda aceite nem supõe validação', () => {
  for (const v of [{versao:'RC22'},{produto:'03'},{plataforma:'Flutter Web'},{variante:'outro'},
    {evidencia:''},{dependencias:false},{recuperacao:''}]) assert.equal(estado(v),'Impedido');
  assert.equal(estado({aprovado:undefined}),'Executado');
  assert.equal(estado({aprovado:false}),'Bloqueado');
  for (const produto of ['08','15','14','14e'])
    assert.equal(avaliar({...escopo,produto},{...ok,produto}).estado,'Impedido');
});
test('Oráculo de replay por conta, competência, lacuna e revisão', () => {
  const eventos = new Map();
  const aplicar = (conta,evento) => eventos.set(conta+'/'+evento[0],evento);
  const {A,B} = base.contas;
  aplicar('A',A.eventos[0]); // interrupção antes do segundo evento
  for (const evento of A.eventos) aplicar('A',evento);
  for (const [id,conta] of Object.entries({A,B})) {
    const informe = {};
    let qtd = 0;
    for (const [key,[,data,centavos]] of eventos) {
      if (!key.startsWith(id+'/')) continue;
      informe[data.slice(0,7)] = [++qtd,centavos,data.startsWith('2025-01') ? 0 : null];
    }
    assert.deepEqual(informe,conta.informe);
  }
  const conferir = ([rev,valor]) => estado({cobertura:rev === base.fonte.retificada[0],
    reconciliado:valor === base.fonte.retificada[1]});
  assert.equal(conferir(base.fonte.original),'Bloqueado');
  assert.equal(conferir([2,54]),'Bloqueado');
  assert.equal(conferir(base.fonte.retificada),'Aprovado');
  const grande = require('./23-coverage.json').at(-1);
  assert.equal(grande.mapped,base.grande.movimentos);
  assert.equal(grande.invested*100,base.grande.investidoCentavos);
});
test('Captura HTTP da API contra informe externo ao cálculo', () => {
  const {snapshot,ledger} = require('../../../../build/23-http.json');
  assert.equal(ledger.revision,base.revisao);
  assert.equal(ledger.complete,true);
  const conta = base.contas.A;
  assert.equal(snapshot.transactions.length,conta.eventos.length);
  let quantidade = 0;
  for (const [,date] of conta.eventos) {
    const tx = snapshot.transactions.find(t => t.date.slice(0,10) === date);
    assert.equal(tx.ticker,conta.ticker);
    quantidade += tx.quantity;
    assert.deepEqual([quantidade,tx.totalBrl*100],conta.informe[date.slice(0,7)].slice(0,2));
  }
  assert.equal(snapshot.assets[0].quantity,quantidade);
});
