# Change 11 · Evidências locais

API 5407c46, Flutter f13e7c0 e Web 99404cd com alterações anteriores preservadas. [Memória e exemplos](conciliacao.md) · [Livro](livro.csv). Sem deploy, transações reais ou alterações na carteira do usuário.

## Implementação e dependências

01 atualiza contrato manual, campos e referência local. Mesmas rotas de carteira e mercado, sem novo corpo de entrada. Os leitores antigos continuam usando entries. O novo incomeBook é opcional, privado e serializado em incomeBookJson no resumo Firestore. Eventos públicos aceitam publicEventId, installment, revision, announcement e recordDate. A API mantém os campos anteriores e os documentos sem metadados continuam legíveis. O React utiliza o modelo legado local e não consome o livro privado .NET.

02 mantém leitura por titular e indica incompletude de eventos separadamente. 03 preserva privacidade no detalhe. 04 a 06 não receberam mutações, recibos ou migração de lançamentos. 07 conserva precedência de ajustes e escolhas de origem. 08 segue bloqueando interpretação fiscal. 09 distingue identidade, unidade e natureza, mas o legado ainda agrupa por ticker. 10 fornece PTAX mensal ou série alternativa explicitamente identificada. Sem fallback numérico observado para conversão do direito.

## Validação

* dotnet build CompreiNoTopo.sln -c Release --no-restore sem erros. Permanecem três avisos NU1510 e NU1903. dotnet test CompreiNoTopo.sln -c Release --no-build aprovado 141/141. IncomeBookTests cobre seis cenários adicionais. Suíte padrão sem ativação específica do emulador.
* flutter analyze --no-pub sem apontamentos. flutter test --no-pub --dart-define=PHASE2_LIMITS=true aprovado 1471/1471. Um teste antigo esperava derivar JCP da posição atual sem histórico. Corrigido para exigir evidência de custódia. Após a proteção final para lançamentos fora do resumo parcial, análise limpa e recorte de proventos, rede e jornadas 94/94. Sem sessão autenticada com o novo servidor.
* npm run lint passou. Suítes Node de cobertura, privacidade e mercado 7/7, sem teste ponta a ponta específico da tela React. Removida a exclusão por ticker e mês, preservada a moeda final manual e impedido o uso da data ex como pagamento na geração automática.
* node tool/contracts/check.cjs, modo --workspace build/stage01-public.json e cinco testes do verificador passaram. 72 rotas .NET locais, 41 operações da captura anterior e 24 rotas Node. OpenSpec 01 e 11 strict passaram, git diff --check sem erros.

## Custo, reversão e limites

A API reaproveita os dados da reconciliação. Nenhuma consulta extra por parcela nem serviço pago. O resumo cresce com até 500 direitos e 500 entradas, com cobertura parcial em caso de corte. Medir tamanho real antes de ampliar e paginar na 12. O custo de reconstrução de quantidade cresce com eventos × transações por ticker. O indicador de cobertura não certifica integralidade externa.

O teste de reversão compara o mesmo extrato com e sem feed, preservando externalId. Não há exclusão de documentos ou reativação de seletor bruto. A desativação operacional do leitor novo ainda não foi ensaiada em ambiente implantado.

## Pendências de aceite

* 2.2 — o modelo suporta retenções e descontos informados nos ensaios. As fontes públicas atuais não comprovam a retenção individual nem a taxa efetivamente aplicada pela corretora. Conferir ajustes reais e validá-los com a 15.
* 2.3 — homologar todos os leitores com a mesma carteira. A API usa corte de São Paulo e 12 meses civis. O Flutter ainda depende do relógio passado ao serviço. Referências mensais e projeção por DY não são comprovantes. O caminho alternativo legado ainda não equivale ao livro completo.
* 3.4 — faltam medição de bytes, leitura persistida no ambiente de destino, homologação autenticada e confronto com extrato independente.
* 3.5 — falta ensaio operacional de desligamento do leitor preservando todos os vínculos.
