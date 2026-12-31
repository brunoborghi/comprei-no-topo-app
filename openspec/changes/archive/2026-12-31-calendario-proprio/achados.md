# Achados

31/12/2026. Tarefas 1.1 a 1.8 e 2.1 a 2.5. A 2.6 é do responsável.

## Conferir

- **Faltam as duas imagens de referência** de `showCntCalendar`, clara e escura, que vêm do CI Linux. Até lá, a fila de imagens falha nelas.
- **Duas perguntas abertas** em [decisoes.md](decisoes.md): a célula em telas estreitas (CQ-01) e os textos novos (CQ-02).
- **Leitor de tela em aparelho: não conferido.** Os rótulos e avisos foram conferidos por teste e, na Web, pela árvore de acessibilidade do Chrome.

## O que muda para quem usa

| Antes | Agora |
|---|---|
| Célula do dia em 48 px, em qualquer aparelho | 44 no toque e 36 com ponteiro |
| Campo de digitação dentro do calendário | Sai (C-03). O campo de data continua aceitando a data digitada |
| Page Up, Page Down, Home e End sem efeito no dia | Mês, e começo e fim da semana dentro do mês |
| Roda e trackpad na horizontal passavam o mês, na Web | Não passam. Ficam o botão, o teclado e o dedo |
| Lista de anos completada com anos apagados fora do período | Só os anos do período. Anda pelas setas |
| Com a seta de mês parada no limite, o foco se perdia | O foco volta para a grade |

## Escolhas sem decisão escrita

- Vão de `x1_5` entre as células de 36: com `x1`, "setembro de 2025" quebrava em duas linhas ao lado das setas.
- Os 36 vêm da altura de controle compacta, que o tema já publica. Nenhum token novo.
- `CntDialog` ganhou `width`, para o diálogo ter a largura da grade.
- A altura é sempre a de seis semanas, para os botões não mudarem de lugar.
- Enter e Espaço escolhem o dia sem fechar, como antes. Arrastar com o mouse não passa o mês.
- Escolher um ano mantém o mês à vista e o dia, limitado ao tamanho do mês, como antes.
- `CntTheme` deixou de configurar o seletor do Material, que ninguém mais usa.

## Testes

Os 14 testes de contrato passaram com o calendário do Material antes da troca e continuam passando. Dezesseis testes falham com o código anterior: 12 dos 14 novos do calendário, três de movimento e um de data fora do intervalo. Os outros dois novos, do mês que acompanha o dedo, e o da data digitada no Registro passam também sem a mudança: são cobertura.

A data digitada já tinha teste na edição, no imposto e no Extrato. Faltava o Registro.

## 2.5, conferência no Chrome

Compilação `--release` com a carteira de exemplo de `tool/ux_sim`. O Chrome rodou **sem janela**, com ponteiro, teclado e toque enviados pelo protocolo de depuração. O calendário abriu sobre o Registro. O movimento reduzido foi pedido por emulação e conferido só no tema escuro.

| Situação | Largura | Visto |
|---|---|---|
| Abrir | 1440 e 390 | Esmaece e cresce sobre o Registro, no meio da tela, nos dois temas |
| Page Up | 1440 | O mês desliza de lado, com os dois meses à vista. Com movimento reduzido, troca direto |
| Arrastar | 390, com toque | A grade segue o dedo, também com movimento reduzido. Solta antes da metade, volta deslizando. Com movimento reduzido, volta na hora. Passando da metade, troca de mês |
| Setas, Enter e Esc | 1440 | O anel aparece inteiro. Enter marca o dia. Esc fecha sem mudar o campo |
| Lista de anos | 1440 e 390 | Abre no ano à vista. Escolher 2025 levou a 30 de novembro de 2025 |
| Selecionar | 390 | O campo recebeu a data escolhida |
| Árvore de acessibilidade | 1440 | Cada dia é um botão de 36 com a data por extenso, e o dia corrente diz "hoje" |

Não conferidos no Chrome: tablet, telas com menos de 390 px, texto a 200%, Safari e Firefox.
