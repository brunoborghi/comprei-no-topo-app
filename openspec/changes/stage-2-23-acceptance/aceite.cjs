const fs = require('node:fs');
const path = require('node:path');
const ids = new Set(fs.readFileSync(path.join(__dirname,'dominios.txt'),'utf8')
  .trim().split('\n').map(row => row.split('|')[0]));
const {versao} = require('./oraculo.json');

function avaliar(escopo, prova = {}) {
  const {produto, plataforma} = escopo;
  const resultado = (estado, motivo) => ({...escopo, estado, motivo});
  if (!ids.has(produto) || escopo.versao !== versao ||
      !['API','Flutter Web','Web React','Flutter nativo'].includes(plataforma) ||
      ['produto','versao','plataforma','variante'].some(k => !escopo[k]?.trim?.() || escopo[k] !== prova[k]))
    return resultado('Impedido','Escopo sem evidência correspondente');
  const requisitos = ['reconciliado','isolado','custoMedido','reversaoTestada','recibosPreservados','cobertura'];
  if (['08','15'].includes(produto)) requisitos.push('fiscalIndependente');
  if (produto.startsWith('14')) requisitos.push('financeiroIndependente');
  const falhas = requisitos.filter(k => prova[k] === false);
  if (prova.despesaNova === true && prova.autorizada !== true) falhas.push('despesa sem aprovação');
  if (falhas.length) return resultado('Bloqueado',falhas.join(', '));
  if (prova.dependencias !== true || !prova.evidencia?.trim?.() || !prova.recuperacao?.trim?.() ||
      typeof prova.despesaNova !== 'boolean' || requisitos.some(k => prova[k] !== true))
    return resultado('Impedido','Faltam evidência, controle, dependência ou revisão independente');
  if (prova.aprovado === false) return resultado('Bloqueado','Reprovado');
  return prova.aprovado === true && prova.responsavel?.trim?.()
    ? resultado('Aprovado',prova.evidencia)
    : resultado('Executado','Aguardando decisão registrada');
}
module.exports = avaliar;
if (require.main === module) {
  const entradas = JSON.parse(fs.readFileSync(process.argv[2],'utf8'));
  if (!Array.isArray(entradas) || !entradas.length) throw Error('Sem escopos');
  const saida = entradas.map(({escopo,prova}) => avaliar(escopo,prova));
  console.log(JSON.stringify(saida,null,2));
  if (saida.some(r => r.estado !== 'Aprovado')) process.exitCode = 1;
}
