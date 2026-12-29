const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawnSync} = require('node:child_process');
const {versao} = require('../2026-12-29-stage-2-23-acceptance/oraculo.json');
const proof = {produto:'12',versao,plataforma:'API',variante:'integração',reconciliado:true,
    isolado:true,custoMedido:true,reversaoTestada:true,recibosPreservados:true,cobertura:true,
    despesaNova:false,dependencias:true,evidencia:'sintética',recuperacao:'teste',responsavel:'teste',aprovado:true};
function run(t, entries) {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(),'controle24-'));
    const input = path.join(dir,'provas.json');
    const out = path.join(dir,'decisoes.json');
    t.after(()=>{
        for (const f of [input,out]) if(fs.existsSync(f)) fs.unlinkSync(f);
        fs.rmdirSync(dir);
    });
    fs.writeFileSync(input,JSON.stringify(entries));
    const result = spawnSync(process.execPath,[path.join(__dirname,'cobertura.cjs'),input,out],{encoding:'utf8'});
    assert.equal(result.status,1,result.stderr);
    return {error:result.stderr, decisions:fs.existsSync(out) && JSON.parse(fs.readFileSync(out,'utf8'))};
}
test('Uma prova válida não libera o conjunto nem certifica financeiro e fiscal', t=>{
    const {decisions} = run(t,[proof,{...proof,produto:'14a'},{...proof,produto:'08'},
        {...proof,produto:'05',reversaoTestada:false}]);
    assert.equal(decisions.length,27*73);
    assert.equal(decisions.filter(d=>d.estado==='Aprovado').length,1);
    assert.equal(decisions.filter(d=>d.estado==='Impedido').length,1969);
    assert.equal(decisions.find(d=>d.estado==='Bloqueado').produto,'05');
});
test('Recusa duplicata',t=>assert.match(run(t,[proof,proof]).error,/Prova duplicada/));
test('Recusa outra versão',t=>assert.match(run(t,[{...proof,versao:'outra'}]).error,/Escopo desconhecido/));
