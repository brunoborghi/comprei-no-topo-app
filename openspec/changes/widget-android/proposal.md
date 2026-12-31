# Proposta: Widget Android (app)

A rota que o widget lê está na mudança de mesmo nome em `comprei-no-topo-api`.

## Por quê

O responsável abre o app várias vezes por dia só para olhar um número, e o número muda com o horário: a variação do dia no pregão, os proventos a receber depois do fechamento, o resultado da semana no sábado. Um widget de tela inicial responde a essa olhada sem abrir o app.

O visual foi decidido num estudo de 30/12/2026, sobre o design system Cume: [Widget Comprei no Topo — estudo visual](https://claude.ai/artifact/2ZkAL32GvQfdgdc8pUx1b7), com as pranchas Direções, Tamanhos, Momentos e Estresse.

## O que muda

1. **Widget de tela inicial no Android,** tamanho 4 × 2, na direção "Número e linha": a variação do dia em display, colorida pelo sinal, o valor em reais embaixo, a linha dos últimos 30 dias com o nível do topo e o ponto de chegada, e uma faixa inferior que muda com o momento.
2. **Quatro momentos pelo relógio:** antes da abertura (o que acontece hoje), pregão (maior alta e maior queda), depois do fechamento (proventos a receber) e dia sem pregão (semana e distância do topo). Um novo topo toma a faixa no dia em que acontece.
3. **Toque:** no número, abre a Visão geral. Na faixa, passa para o próximo cartão do dia.
4. **Atualização em segundo plano,** no máximo a cada 15 minutos, lendo `GET /api/v1/portfolio/widget`. A troca de momento não depende de rede.
5. **Estados desenhados:** dado antigo, sem dado, zero, valores ocultos, tema claro e escuro.
6. **Outros tamanhos** (2 × 2, 4 × 1 e 4 × 3) numa segunda onda.

## O que não muda

- O app não calcula variação, provento nem topo para o widget: mostra o que a API declara.
- Nenhuma tela existente muda. A variação do dia da carteira é um número novo, e a Visão geral só passa a mostrá-lo se a tarefa 2.9 for aprovada.
- iOS e Web não ganham widget nesta mudança.

## Dependências

- `widget-android` em `comprei-no-topo-api`, Onda 1, publicada.
- Pacote novo: `home_widget` 0.11, que já traz Jetpack Glance e WorkManager. Entra na tabela de stack de `AGENTS.md` na tarefa 2.1.
- Código Kotlin próprio no projeto Android, o primeiro com desenho e rede fora do Dart (ver D0 em `design.md`).

## Riscos

- **Dois desenhos da mesma marca.** O widget é desenhado em Kotlin, porque o Flutter não desenha com o app fechado. As cores e medidas saem de `design-tokens.json` por geração, para não virarem uma segunda cópia à mão.
- **Sessão em segundo plano.** A tarefa usa o SDK nativo do Firebase, no mesmo aplicativo e na mesma sessão. Sem sessão, o widget mostra "Sem dado" e pede para abrir o app. É o ponto que ainda depende de prova em aparelho.
- **Atualização mais lenta que 15 minutos.** É o mínimo do Android, não uma garantia: com o app pouco usado, o sistema espaça as tarefas. A hora do dado na tela cobre esse caso.
- **Dinheiro na tela inicial.** O widget segue "Valores ocultos" do app. Percentual e forma do gráfico continuam.
- **Bateria e cota.** Uma chamada a cada 15 minutos, com resposta `304` quando nada mudou.
- **Imagem não é texto.** O leitor de tela recebe a frase de leitura como descrição, e a escala de texto do sistema só vale se o desenho a aplicar (ver Q-03).

## Fora de escopo

- Fato relevante na faixa do pós-fechamento. A investigação está na proposta da API.
- Configuração por widget (escolher ticker, carteira ou cartão fixo).
