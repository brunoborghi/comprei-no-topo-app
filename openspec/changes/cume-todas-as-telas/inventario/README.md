# Inventário e lacunas

Levantamento de 29/12/2026, sobre a `main` em `a468df98`. Cada arquivo traz as superfícies da área, as lacunas com evidência `arquivo:linha`, o comportamento acima de 1440, os arquivos que a onda tocaria, as decisões do responsável e o que não foi verificado.

Tudo vem de leitura de código. Nenhuma tela foi aberta: as larguras de 1920 e 2560 são conta sobre o código.

| Arquivo | Área | Superfícies | Lacunas | Prefixo |
|---|---|---|---|---|
| [design-system.md](design-system.md) | O próprio sistema: tokens, componentes, literais, largura, estados, movimento | — | 46 | DS |
| [visao-geral.md](visao-geral.md) | Visão geral e Pendências | 39 | 29 | VG |
| [ativos-e-raio-x.md](ativos-e-raio-x.md) | Meus ativos, Tabela, Raio-X, Registro e Produtos | 43 | 42 | AT |
| [proventos-e-extrato.md](proventos-e-extrato.md) | Proventos e Extrato | 34 | 36 | PE |
| [risco-e-metas.md](risco-e-metas.md) | Risco e metas | 26 | 35 | RI |
| [mercado-e-panorama.md](mercado-e-panorama.md) | Mercado e Panorama de mercado | 34 | 39 | ME |
| [explorar-fire-e-ir.md](explorar-fire-e-ir.md) | Explorar, Independência financeira e Imposto de Renda | 47 | 64 | EX |
| [travessia-entrada-e-moldura.md](travessia-entrada-e-moldura.md) | Travessia, entrada e conta, moldura, Arquivos, IA e Administração | 46 | 38 | TM |
| | **Total** | **269** | **329** | |

## Lacunas por classe

| Classe | VG | AT | PE | RI | ME | EX | TM | Soma das áreas |
|---|---|---|---|---|---|---|---|---|
| Estados | 5 | 10 | 8 | 8 | 5 | 22 | 5 | 63 |
| Largura | 8 | 1 | 10 | 7 | 12 | 11 | 2 | 51 |
| Componente | 4 | 6 | 7 | 6 | 5 | 10 | 13 | 51 |
| Vocabulário | 4 | 9 | 6 | 6 | 6 | 7 | 9 | 47 |
| Hierarquia | 1 | 5 | 3 | 5 | 3 | 4 | 3 | 24 |
| Acessibilidade | 2 | 4 | 0 | 2 | 4 | 6 | 2 | 20 |
| Responsivo | 2 | 5 | 1 | 1 | 2 | 2 | 2 | 15 |
| Token | 3 | 1 | 1 | 0 | 2 | 2 | 1 | 10 |
| Movimento | 0 | 1 | 0 | 0 | 0 | 0 | 1 | 2 |
| **Total** | 29 | 42 | 36 | 35 | 39 | 64 | 38 | 283 |

Origem nas sete áreas: cerca de 230 de tela (a tela não usa o que existe) e cerca de 50 do sistema (falta componente ou parâmetro). As 46 do inventário do sistema reúnem e detalham essas últimas.

## Resumo por tela

| Tela | Rota | Lacunas principais | Onda | Risco |
|---|---|---|---|---|
| Visão geral | `/visao-geral` | Teto de 1680 (VG-01). Faixa vazia de até 392 px abaixo da coluna lateral, já a partir de 1200 (VG-02). Painel de mercado em 5:7 dentro de 392 px com texto ampliado (VG-09). Altura de gráfico presa à janela (VG-12, VG-13) | 2 | Médio |
| Pendências | `/pendencias` | Falha não ocupa a página e dado antigo sem a hora (VG-15, VG-16). Valores ocultos trocam a tela por uma frase | 2 | Médio |
| Meus ativos | `/ativos` | Valor principal preso num de três cards iguais (AT-01). Falha de Produtos sem código aparece como vazio (AT-39) | 3 | Médio |
| Tabela | `/ativos` (a partir de 1200) | Maiúsculas forçadas e "Mais N colunas" sem foco, no componente (AT-14, AT-15). Topo e painel são Categoria A | 3 | Médio |
| Raio-X | painel | Checklist, nota e IA somem com valores ocultos (AT-21). Aba Técnica em branco sem gráfico ao vivo (AT-24). Carregando, falha e ausência se confundem (AT-20, AT-23) | 4 | Alto |
| Registro e Produtos | folha ou diálogo | Estados e vocabulário. Detalhe em tela larga sem referência | 5 | Médio |
| Proventos | `/proventos` | Indicadores com cerca de 748 px cada e gráfico mensal achatado em 2560 (PE-01 a PE-04). Conferência e stocks somem com valores ocultos (PE-12). Três nomes para o mesmo dinheiro (PE-27) | 6 | Médio |
| Extrato | `/extrato` | Vazio sem ação (PE-15). Histórico e painel do registro montam dinheiro, máscara e paginação à mão (PE-20 a PE-25) | 6 | Médio |
| Risco e metas | `/risco` | Carteira vazia mostra R$ 0,00 em Simulações (RI-13). Deslizantes de nota sem o nome do ativo no leitor de tela (RI-23). Correlação usa 670 de 2244 px (RI-31). Passar o mouse numa meta reconstrói o editor (RI-25) | 7 | Médio |
| Mercado | `/mercado` | Atualização automática para sem aviso na tela cheia do celular (ME-06). Sobram 150 px para as velas nesse modo (ME-04). Título mostra "^BVSP" (ME-08). Velas sem leitura para leitor de tela (ME-19) | 8 | Alto |
| Panorama de mercado | `/noticias` | Fluxo em verde e vermelho, contra `graficos.md` 3.10 (ME-30). Uma coluna só em tela larga. Margem de 24 onde a regra pede 32 | 9 | Médio |
| Explorar | `/explorar` | Comparador formata números à mão e não tem ajuda de termo (EX-01, EX-04). "N/D" no lugar do travessão | 10 | Baixo a médio |
| Independência financeira | `/fire` | Não usa o andaime e a margem não chega a 32 (EX-19). Valores ocultos trocam a estrutura por frase (EX-24) | 11 | Médio |
| Imposto de Renda | `/ir` | Falha esconde a escolha do ano, e cada consulta descarta o relatório (EX-39, EX-40). Painéis com ações fora do rodapé e erros numa nota final (EX-43, EX-44) | 12 | Médio a alto |
| Travessia | `/travessia` | Refluxo das cinco abas. Colunas de Topos calculadas na tela. Esqueleto por aba | 13 | Médio |
| Entrada e conta | — e painel | Curva própria nas boas-vindas (DS-42). Teclado para pular. Textos | 14 | Baixo |
| Moldura | todas | Margem do cabeçalho difere da página até 1439 (TM-21). Sem aviso de conexão (TM-36). Verificador não lê `lib/app` | 15 | Alto |
| Arquivos e IA | folha ou diálogo | Texto da IA sem limite de leitura (TM-32). Falha ao atualizar esconde a análise anterior (TM-31) | 15 | Médio |
| Administração | `/admin` | Faixa de indicadores | 15 | Baixo |
| Sistema | — | Grade que reflui, andaime, máximo por item, sem conexão, hora do dado antigo, "n/a", seis larguras, literais | 1 e 16 | Alto na 1, baixo na 16 |

## Limites do levantamento

Ver "Não verificado" em cada arquivo. Em comum: nenhuma tela foi aberta em 1920 nem em 2560, não houve leitor de tela, contraste medido, texto a 200% em aparelho nem medição de quadros. `flutter test` não rodou.
