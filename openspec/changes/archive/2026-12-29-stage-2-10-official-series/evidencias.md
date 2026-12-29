# Evidências da 10 · Séries oficiais

Implementação local sobre API 5407c46, Flutter f13e7c0 e React 99404cd, preservando alterações precedentes. Sem deploy, gravação em carteira real ou agendador adicional.

[Oráculo anterior](oraculo.md) · [Manifesto, fontes e reversão](manifesto.md) · [Comparação com finbr](comparacao.md) · [Verificador offline](comparar.cjs)

## Resultado por cenário

| Ensaio | Observado |
|---|---|
| Descoberta | 21 titulares autorizados no emulador. 2001 operações no último titular, oito páginas cheias e uma final. PETR4 deduplicado e VALE3 na última linha. Alterar o titular na operação 501 interrompeu a leitura. |
| Retificação | Primeira publicação de 12 meses. Repetição idêntica com zero pontos gravados. Abril alterado de 1,23 para 1,24, somente um ponto novo e duas revisões no total. |
| Integridade | Ano com mês faltante recusado. Primeiro ZIP sintético válido seguido de falha HTTP no segundo download sem dados para publicação do segundo ano. A geração anterior permaneceu íntegra no teste de persistência. |
| Origem | Tentativa de gravar 99 por fallback interativo não substituiu 1,24. Origem mensal incompatível recusada. |
| Eventos | Regressão administrativa de 249/250/251 da 07 na suíte. Verificação adicional de limite antes da gravação automática e pré-condição de revisão. A 11 deve validar integralmente a identidade econômica dos eventos. |
| Comparação pública | Três datas em duas séries, seis pares iguais na unidade de origem. Diferença após anualização mantida no relatório. |

## Dependências e contratos

01 mantém 72 rotas .NET locais, 41 operações da captura pública anterior e 24 rotas Node. Atualizados contrato manual da operação, Firestore, verificador de caminhos e referência. A rota existente segue com autenticação administrativa ou segredo do cron, sem incluir titulares no resumo. Mantidos contadores e aliases. A 02 orienta a paginação, a 03 a privacidade e as 04 a 06 a repetição segura e revisão. A 07 fornece leitura estrita e proteção de eventos, a 08 impede inferir resultado fiscal e a 09 orienta origem e unidades. A série mensal legada ainda é por ticker. Não há novo cliente Flutter ou React para a rota administrativa. Nenhuma mudança de componentes, protótipo, Widgetbook ou leitor Web.

Exemplo de resposta parcial reduzida e ilustrativa

~~~json
{"synced":false,"pending":["cotahist/2024"],"partitions":[{"source":"cotahist","year":2024,"accepted":0,"changed":0,"gaps":1,"partialYear":false}],"discoveredTickersCount":1}
~~~

## Execuções

* dotnet build CompreiNoTopo.sln -c Release --no-restore passou com três avisos, NU1510 e NU1903 já registrados. dotnet test CompreiNoTopo.sln -c Release --no-build passou 135/135 com TEST_DIVIDENDS=1 e emulador 127.0.0.1:18587 no ciclo completo. Antes da repetição dois testes falharam por apontar para o processo encerrado. Subconjunto OfficialSeriesTests passou 3/3 com o emulador.
* flutter analyze --no-pub sem apontamentos. flutter test --no-pub --dart-define=PHASE2_LIMITS=true passou 1471/1471.
* node comparar.cjs passou sobre as respostas públicas congeladas. Verificador de contratos normal e --workspace build/stage01-public.json passou. Testes do verificador 5/5. OpenSpec 01 e 10 strict válidos. git diff --check sem erros.
* Sem suíte React adicional porque o consumidor é o workflow. Sem medição de fatura ou CI remota.

## Limites e aceite

2.2 permanece parcial. A geração transacional e histórico de alterações são dos fechamentos mensais. PTAX permanece em memória com verificação de meses, CVM e proventos usam proteção de revisão, sem o mesmo diário de alterações dos preços. O calendário validado é a cobertura mensal do arquivo e as datas da amostra SGS, sem certificação de cada pregão por ativo. Cobertura da CVM não comprova ausência de evento por fundo. A lista de titulares é explícita e não consulta todos os perfis do banco. O cron conserva sua lista de símbolos. Não habilitar descoberta ampla sem dimensionamento.

3.4 aguarda homologação operacional e medição de custo. O item 4.2 anterior continua aberto para HGRU11, VISC11, MCCI11, PETR4, BBSE3, UNIP6, GOOG e IRS em ambiente autorizado. 3.5 aguarda ensaio de pausa e retomada em ambiente implantado. A opção de pausa existe no servidor e o workflow continua único. A proteção contra substituição foi testada no emulador. Não foi acionada sincronização real.
