# Change 22 · Evidências locais de 23/12/2026

Bases API 5407c46, Flutter f13e7c0 e Web 99404cd, com alterações anteriores nas árvores de trabalho. Massa sintética. Sem deploy, escrita em conta real ou contratação. [Oráculo](oraculo.md) · [Memória](memoria.md) · [Decisão](decisao.md) · [Checklist](tasks.md).

## Dependências e comportamento anterior

- [11 · renda](../2026-12-29-stage-2-11-income-events/evidencias.md) fornece direitos históricos, status e cobertura. O limite de parcelas continua valendo. Não confundir amostra parcial com ausência de pagamentos.
- [13 · preço](../2026-12-29-stage-2-13-asset-pricing/evidencias.md) fornece referência de avaliação quando disponível. Não deduzir data de DY pela atualização do preço.
- [14 · rentabilidade](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md) permanece independente. Nenhuma estimativa do simulador entra no histórico observado ou na declaração fiscal.
- [20 · metas](../2026-12-29-stage-2-20-account-targets/evidencias.md) não possuía meta FIRE individual persistida. Implementado leitor opcional com revisão própria. Não houve preenchimento automático nem criação de rotina de gravação.

Na inspeção inicial, MagicNumberService dividia proventos antigos pela posição atual, inclusive total acumulado sem janela. O simulador Web podia iniciar com R$ 515 mil se o patrimônio fosse zero. Usava DY como taxa de retirada, mantinha piso no crescimento e fixava o calendário em 2026. A Web também tinha R$ 10 mil/mês em Proventos. Antes desta entrega, Flutter já calculava os retornos mensais equivalentes e prazo nulo fora da janela. Essa proteção foi preservada.

## Testes e resultado

| Camada | Execução | Evidência |
|---|---|---|
| API | dotnet build CompreiNoTopo.sln -c Release --no-restore e dotnet test CompreiNoTopo.sln -c Release --no-build | 243 aprovados, 0 ignorados. FireReferenceTests cobre compra recente, parcela futura, data de corte, livro vazio ou parcial, ausência de FX, duplicidade, revisão e reversão em memória. |
| Flutter | flutter analyze --no-pub e flutter test --no-pub --dart-define=PHASE2_LIMITS=true -r expanded | 1.517 aprovados. Dois informes preexistentes de estilo, sem erro ou warning. fire_assumptions_test cobre inflação, aporte, prazo, restauração e preservação da revisão. explore_fire_tax_product_test cobre gráfico, troca de horizonte, espera, falha, edição, unidades e quatro combinações de livro parcial com referência individual em 390 e 1200 × 900, claro e escuro. |
| Web | npm run lint, node --test tools/*.test.* e npm run build | 18 aprovados. fire-projection.test.mjs cobre prazo, taxa zero, aporte nulo, perda da referência inválida, arredondamento e meta imutável. Verificação de tipos e build concluídos. |
| Contratos | node tool/contracts/check.cjs --check build/stage01-public.json e node --test tool/contracts/check.test.cjs | 75 rotas .NET, 41 operações públicas e 24 rotas Node. 5 testes aprovados. |
| OpenSpec e Git | openspec validate stage-2-22-fire-assumptions --strict e git diff --check nos três repositórios | Aprovados. |

Avisos do build .NET NU1510 e NU1903 em Microsoft.OpenApi 2.0.0. Vite sinaliza configuração e tamanho de blocos. Os resultados numéricos constam na memória. Testes anteriores que exigiam unidades a partir de histórico sem DY foram atualizados para exigir indisponibilidade. A correção do cenário conservador Web passou na nova compilação.

## Contratos, custo e reversão

GET /api/v1/portfolio recebeu fire opcional. Exemplo serializado nos OpenAPI dos dois clientes. Firestore descreve fireTarget opcional. Regras Web preservam o campo e excluem criação e edição pelo cliente. Atualizados tools/surface.json, tool/contracts/reference.json, contratos.csv e campos.csv após comparar candidatos. Nenhuma nova rota, coleção, índice ou alteração dos aliases. A captura contracts.runtime.json permanece equivalente após normalizar fim de linha. O inventário de rotas não comprova sozinho a resposta de produção.

O backend reutiliza perfil e resumo já lidos, com agrupamento em memória do livro limitado pela change 11. Não há consultas por ativo ou por cenário. Flutter recebe o bloco na leitura normal. A Web usa o perfil autenticado para meta e faz uma consulta adicional do snapshot ao abrir FIRE para obter o livro. Recalcular três cenários de 30 anos percorre 1.080 passos mensais. Sem gravação na simulação. Foram estimados caminhos de leitura, não latência ou custos faturados.

O ensaio de reversão suprimiu fire e preservou o snapshot original. A restauração local recuperou a meta individual sem alterar o mapa de entrada. Nenhum rollback de infraestrutura foi executado.

## Homologação final · change 23

Item 3.4 aberto. Conferir conta autorizada com livro real, datas e câmbio, origem de DY, regras em ambiente integrado, leitura de perfil com e sem meta individual, divergência entre cliente antigo e novo, recuperação após falha, máscara e teclado. Medir custo do GET adicional e latência. Conferir navegador e aparelho em 390 × 844 e 1200 × 900 nos dois temas, mais 360 e 1440 para valores e retorno. Os testes simulados não encerram esse aceite. As pendências das changes 1 a 21 permanecem reservadas para o final.
