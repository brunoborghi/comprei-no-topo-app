# Achados, Onda 16, frente C (capturas e quadros)

## Defeito encontrado, não corrigido

| Item | Prova | O que falta |
| :--- | :--- | :--- |
| `CntEqualHeightRow` (`lib/core/widgets/cnt_primitives.dart`) prende o filho esticado na altura antiga quando ele cresce depois | Teste isolado: filho esticado a 300, que passa a pedir 500, fica com 300 e estoura 200 px. Em Risco e metas com área larga (janelas de 2484 e 2560 sem a barra lateral, e 2560 com ela), "Correlação entre classes" estoura 121 px | Corrigir no núcleo, com teste em que o filho cresce depois da primeira montagem |

- Em Risco, o estouro aparece com os dados do catálogo (nove classes) quando o tempo avança em etapas. Com um avanço único de 2 s não aparece, e por isso `cume_risco_test.dart` passa. De 1440 a 2400 não apareceu.
- No app compilado, com os dados do simulador (oito classes comparadas), o card saiu inteiro. Não verifiquei com nove classes no navegador.
- O que faz o card crescer depois da primeira montagem não foi apurado.
- `raio-x-tecnica` em 390 estoura 0,2 px embaixo. Não apurei onde.

## Quadros em 2560 (16.5)

30/12/2026, das 06:25 às 06:40. Mesmo roteiro da 1.14 (`evidencias/medir-quadros.cjs`), mesma máquina, 2560 por 900, tema escuro, `--release`, Chrome sem janela, três execuções por passada. Para separar o efeito do código do efeito do dia, compilei também a versão da medida 1.14 (`3e9b7441`) e medi as duas na mesma sessão, em duas passadas. `tool/ux_sim` é igual nas duas versões.

Uma diferença no roteiro: o toque na aba Lista de Meus ativos mudou de `[2397, 288]` para `[2412, 372]`. No layout atual, o ponto antigo não acerta a aba.

### Trabalho por quadro, p95 em ms

| Tela | 1.14, em 29/12 | `3e9b7441`, hoje (passada 1 · passada 2) | `147a6a07`, hoje (passada 1 · passada 2) |
|---|---|---|---|
| Visão geral | 4,3 · 3,8 · 4,0 | 6,8 6,4 5,8 · 4,7 4,7 4,9 | 11,8 10,8 11,7 · 10,0 9,3 9,6 |
| Meus ativos, lista | 4,4 · 3,8 · 3,8 | 5,0 6,0 6,4 · 4,1 3,6 4,2 | 6,5 6,6 6,8 · 5,4 5,3 4,6 |
| Raio-X | 5,7 · 5,5 · 5,9 | 9,1 8,7 9,3 · 6,8 7,5 7,1 | 9,9 10,2 10,4 · 8,1 7,7 7,2 |
| Mercado | 3,9 · 4,0 · 4,0 | 5,4 5,9 5,8 · 5,5 4,7 4,5 | 5,7 6,0 5,3 · 4,4 4,6 4,9 |
| Proventos | 7,2 · 7,2 · 7,1 | 15,7 15,1 14,7 · 11,5 11,7 11,4 | 7,3 6,5 5,9 · 7,8 6,3 7,1 |

### Maior quadro, em ms

| Tela | 1.14, em 29/12 | `3e9b7441`, hoje | `147a6a07`, hoje |
|---|---|---|---|
| Visão geral | 4,5 · 4,1 · 4,8 | 8,4 9,1 7,4 · 5,1 5,7 5,3 | 15,6 11,8 17,3 · 11,0 10,1 11,3 |
| Meus ativos, lista | 6,7 · 4,8 · 4,5 | 7,0 6,9 7,5 · 5,8 4,9 4,9 | 8,3 10,5 8,3 · 6,2 5,9 6,0 |
| Raio-X | 6,3 · 6,4 · 6,3 | 10,2 9,4 11,1 · 7,0 8,8 7,7 | 13,7 13,2 12,9 · 8,8 8,0 8,3 |
| Mercado | 4,2 · 4,3 · 4,7 | 5,8 6,7 5,8 · 5,6 4,9 4,8 | 6,5 6,2 5,7 · 5,7 5,4 6,1 |
| Proventos | 37,9 · 37,6 · 35,8 | 52,7 52,2 52,7 · 37,8 39,4 38,0 | 10,9 14,0 11,3 · 11,0 9,4 15,2 |

### Leitura

- **Visão geral ficou mais pesada: cerca do dobro do trabalho no p95.** Continua abaixo dos 16,7 ms de um quadro, mas uma das seis execuções teve um quadro de 17,3 ms.
- **Proventos melhorou.** O quadro de 38 a 53 ms não apareceu mais. O maior foi 15,2 ms.
- **Meus ativos e Raio-X subiram pouco. Mercado ficou igual.**
- As causas não foram verificadas.
- **Batidas perdidas e quadros por segundo não são comparáveis com a 1.14.** Hoje, as duas versões perderam de 19 a 26 batidas por execução em todas as telas, com mediana de 16,8 a 19,6 ms. Uma página vazia, sem o app, perdeu de 18 a 20, com mediana de 17,9 a 18,5 ms. A irregularidade existe sem o app. A causa não foi apurada.
- Os números de hoje são mais altos também na versão antiga. Compare as duas colunas de hoje, e não a de 29/12 com a atual.

### O que mais rodava na máquina

Dez `flutter_tester` de outras sessões ficaram abertos o tempo todo, sem consumo visível na amostra. Nenhum `dart` ou `flutter` compilava no fim das passadas. A CPU total estava em 49% e 36% no fim de cada passada, com editor e outros programas abertos.

Não medi: ponteiro, abertura, a aba Por classe na comparação, outros navegadores e aparelhos.

## Capturas (material para 16.7)

`test/widgetbook/cume_telas_capture.dart` gera as imagens a partir do catálogo. Não roda no CI, porque o nome não termina em `_test.dart`. O modo de usar está no topo do arquivo. As imagens não entram no repositório.

No motor de teste, o gráfico de velas é só um marcador. Mercado e Raio-X têm também capturas do app compilado, com o gráfico real.

## O que as capturas de 2560 mostram

Nada disto foi corrigido.

- **Risco e metas:** o estouro acima. O card "Volatilidade" e "Retorno ajustado ao risco" tem a metade de baixo vazia. "Maiores exposições" também sobra embaixo.
- **Visão geral:** "Renda passiva" e "Risco" têm três indicadores na metade esquerda e nada na direita. "Maiores altas e quedas" e "Risco × retorno por classe" sobram embaixo.
- **Mercado:** os cinco cartões de índice param cerca de 250 px antes da borda direita.
- **Imposto de Renda:** ao lado de "Composição da base", a coluna direita tem duas linhas e um vazio grande. Nos registros, nome e valor ficam a cerca de 2.000 px.
- **Independência financeira:** "Renda da carteira" deixa um vazio ao lado de "Composição do saldo". O quinto cartão do Magic Number fica sozinho na linha.
- **Travessia:** a data dos marcos fica a mais de 1.500 px do título (já em `onda-13.md`).
- **Proventos:** "Proventos por classe" sobra embaixo (já em `onda-6.md`).
- **Explorar:** em Buscar, o nome fica a cerca de 1.300 px do preço. Em Alertas, o formulário ocupa cerca de um terço do card.
- **Panorama:** no Focus, o título da tabela fica cerca de 11 px mais baixo que os dois vizinhos.
- **Textos da IA:** o texto para em 680 e o resto do card fica vazio.
- **Administração:** três campos à esquerda e o resto vazio.
- **Raio-X:** "Proventos recebidos" fica sozinho na terceira linha de "Minha posição".
- **Tela de falha:** a mensagem fica no alto em Meus ativos e Independência, e no meio em Visão geral, Pendências e Risco e metas.
