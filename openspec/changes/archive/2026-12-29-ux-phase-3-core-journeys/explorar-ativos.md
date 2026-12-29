# Explorar Ativos · fase 3

[Aplicação local](http://localhost:51939/#/explorar) · [Comparativo](../2026-12-29-improve-portfolio-ux/comparativo.html)

## Revisão autenticada

Flutter Web com sessão existente. As medidas são da área de visualização em pixels lógicos. A matriz registra inspeção das abas. As interações abaixo foram distribuídas entre os cenários.

| Área | 390 × 844 claro | 390 × 844 escuro | 1440 × 900 claro | 1440 × 900 escuro |
| --- | --- | --- | --- | --- |
| Buscador | Conferido | Conferido | Conferido | Conferido |
| Fundos Imobiliários | Conferido | Conferido | Conferido | Conferido |
| Comparador | Conferido | Conferido | Conferido | Conferido |
| Alertas de Preço | Conferido | Conferido | Conferido | Conferido |

## Roteiro e decisões

1. **Buscador.** Aguardar a primeira resposta sem mensagem prematura de lista vazia. A sessão retornou 506 resultados e a busca PETR retornou seis. Abrir PETR3 e voltar. A consulta e os seis resultados devem continuar visíveis. Alternar as abas e conferir a seleção de comparação.
2. **Fundos Imobiliários.** Aguardar a carga independente do catálogo. Pesquisar HGLG, alternar a aba e retornar. A consulta manteve um resultado. Conferir o detalhe pelos cartões. O radar agora omite colunas de vacância e cap rate sem cobertura e evita repetir a classe como setor. A liquidez em reais exige o campo próprio do serviço. Volume sem unidade confirmada não serve para esse cálculo.
3. **Comparador.** Procurar por ticker, nome ou setor. Selecionar PETR3 e PETR4. Na sessão, só dois indicadores tinham valores. O controle Mostrar indisponíveis revela linhas sem dados. Uma vitória exige ao menos dois valores comparáveis. Dados incompletos não devem gerar nota ou gráfico com zeros artificiais. Abrir o detalhe pelo ticker e fechar com Escape no desktop.
4. **Alertas de Preço.** Abrir pelo Raio-X de PETR3. Conferir o ticker e o preço-alvo em branco, inclusive depois de alternar as abas. Enviar vazio deve indicar o campo inválido. O formulário aguarda a confirmação do serviço. Sucesso e falha de gravação foram simulados em testes, sem criar ou excluir alertas reais.
5. **Raio-X.** No celular, conferir a página de detalhe e o retorno. No desktop, conferir o painel lateral. Em PETR3 foram inspecionados Bazin e Graham, múltiplos e DRE, proventos e extrato. Nos FIIs AAGR11 e HGLG11, conferir o perfil de fundo sem exigir DRE de empresa. Os campos se adaptam à largura. Para ações americanas, os preços nativos usam USD. A ausência de perfil não autoriza inventar fundamentos.

## Carregamento e recuperação

| Região | Primeira resposta pendente | Verificação |
| --- | --- | --- |
| Buscador | CntAreaSkeleton de exploração | Atraso, falha, nova tentativa, sucesso, atualização com conteúdo anterior e vazio real |
| FIIs | CntAreaSkeleton de exploração independente | Troca de aba durante a carga, erro e recuperação |
| Comparador | CntAreaSkeleton compacto | Espera pelo catálogo e liberação da escolha de ticker |
| Alertas | CntAreaSkeleton compacto | Separar leitura inicial e envio do formulário |
| Raio-X | CntAreaSkeleton compacto | Transição para o perfil e tratamento de falha sem dados fictícios |

Os testes de recuperação de Explorar usam as quatro configurações de largura e tema. Os testes do bloco de alertas usam respostas controladas. Os perfis de renda fixa, Tesouro, cripto, ETF e ações dos EUA têm cobertura automatizada. A inspeção autenticada de detalhes concentrou-se em ações brasileiras e FIIs.

## Limites da evidência

- Na leitura inicial havia 363 fundos e o serviço indicava 703 registros brutos. O provedor pagina antes de separar os FIIs de outros fundos. O número inicial não era um total exclusivo de FIIs.
- A revisão foi feita no navegador. Não houve operação financeira, publicação ou teste em aparelho físico.
- A nova paginação percorre as páginas previstas pelo total bruto, inclusive quando uma página intermediária não traz FIIs. Remove duplicatas por ticker e sinaliza o teto de 25 páginas. Em validações sucessivas, a origem retornou contagens diferentes. Não há garantia de uma fotografia estável do mercado.

## Revalidação autenticada após a investigação

| Cenário | Radar | PETR3 e PETR4 |
| --- | --- | --- |
| 390 × 844 claro | 431 FIIs únicos | 6 linhas com dados |
| 390 × 844 escuro | 431 FIIs únicos | 6 linhas com dados |
| 1440 × 900 claro | 431 FIIs únicos | 6 linhas com dados |
| 1440 × 900 escuro | 431 FIIs únicos | 6 linhas com dados |

A mesma seleção foi mantida ao alternar largura e tema. O total variou entre cargas independentes (410 e 431). A regressão com 703 registros brutos simulados confirma 12 páginas, inclusive páginas vazias e repetidas.

A comparação passou de duas linhas preenchidas em 15 para seis em 25. Cinco traziam os dois valores (variação diária, último provento, máxima de 52 semanas, margem Bazin e DY). Valor de mercado estava disponível apenas para PETR4. As quatro linhas adicionais são informativas e não somam vitórias. O teste de expansão e recolhimento das linhas indisponíveis foi feito no desktop escuro. A mínima zerada foi descartada.

A consulta complementar aceita apenas dados cadastrados como dump ou dadosdemercado_api, sem preencher lacunas a partir de reference. Nenhuma alteração foi aplicada ao backend. Ver [pendências da etapa 2](etapa-2-api-mercado.md).
