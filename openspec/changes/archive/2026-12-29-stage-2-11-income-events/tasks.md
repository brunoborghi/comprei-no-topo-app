# Etapa 2 · 11 · P1 · Direito a proventos, moeda e reconciliação

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/dividends-and-ledger/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)
- [x] 1.2 Reproduzir com 10 unidades na data de direito, zero no pagamento, duas parcelas, um lançamento manual e FX ausente. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Modelar evento público, parcela e revisão, direito privado com posição elegível na data correta e liquidação ligada ao lançamento. Confirmar datas de anúncio, direito, ex e pagamento separadas, com situação explícita e regras de ajuste por desdobramento.
- [ ] 2.2 Entregar unitário, quantidade de direito, bruto, retenção, outros descontos, líquido, moeda nativa, taxa aplicada, fonte e data. Conferir TotalBrl manual e evitar câmbio duplo. Impedir que taxa ausente vire 1 ou 5,72 observado. Preservar overrides auditáveis.
- [ ] 2.3 Homologar JCP e dividendo no mesmo dia, parcelas, FII, renda internacional, venda posterior, retificação e duplicidade manual. Conciliar por competência e caixa. Fixar janela comum de 12 meses com fuso, limites, ano bissexto e período de cobertura. Separar previsão por metodologia.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que um ativo foi vendido após a data de direito e recebeu duas parcelas em datas distintas. Conferir que cada parcela mantém a quantidade histórica correta e não reaparece se já vinculada ao extrato.
- [x] 3.2 Automatizar o cenário em que a data de pagamento ou o câmbio de evento internacional está ausente. Conferir que o evento não vira pagamento confirmado por data ex e o total em reais sinaliza cobertura incompleta.
- [x] 3.3 Verificar também o caso de conferência de quantidade elegível. Quando o direito era de dez unidades, com valor unitário sintético de 2 BRL, retenção informada de 3 BRL e nenhuma outra despesa, confirmar que a memória apresenta bruto de 20 BRL e líquido de 17 BRL mesmo que a posição atual esteja encerrada.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar livro de direitos e conciliação por parcela.
- [ ] 3.5 Ensaiar a reversão. Comparar por evento em paralelo, mantendo lançamentos manuais intactos. Desligar a leitura nova sem apagar vínculos e não reativar bruto sem cobertura.
- [x] 3.6 Rodar `openspec validate stage-2-11-income-events --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.

[Evidências e pendências](evidencias.md) · [Conciliação](conciliacao.md) · [Livro de direitos](livro.csv)
