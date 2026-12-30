# Achados, Onda 16, frente K (Visão geral: "Renda passiva" e "Risco")

Aplica a R-20 (30/12/2026).

**Mudou depois:** o mínimo do par deixou de ser o dos gráficos, e em 1920 com a barra aberta os dois empilham (R-28, `onda-16-l.md`).

## O que mudou

- **Lado a lado.** "Renda passiva" e "Risco" formam par como os gráficos vizinhos: mesma `CntFlowGrid`, mesmo mínimo (720 mais o preenchimento) e mesma altura. Nenhuma medida nova.
- **Ordem em Fundamentos.** "Risco" vem logo depois de "Renda passiva", em toda largura. Antes vinha depois de "Risco × retorno". Registrado em `flutter-overrides.md`, M-12.
- **Técnica.** A ordem não mudou. Os dois já eram vizinhos, com "Risco" primeiro, e por isso "Risco" fica à esquerda.
- **Camadas.** Cada bloco continua no próprio `RepaintBoundary`. O teste da frente E passa com o par novo.

## Medidas

Altura da página pronta, com os dados do catálogo:

| Janela | Fundamentos | Técnica |
| :--- | :--- | :--- |
| 2560 | 3.998 para 3.797 px | 4.558 para 4.357 px |
| 1920 | 4.066 para 3.915 px | 4.632 para 4.496 px |
| 1440 e menores | igual | igual |

## Conferência

- 108 capturas antes e 108 depois: nove estados, seis larguras, duas visões, tema escuro. Em Técnica, até 1440, todas são idênticas pixel a pixel. Vazia e Falha não mudam em nenhum caso.
- Valores ocultos: os reais dos dois cards seguem cobertos. Os percentuais visíveis são os mesmos de antes.

## Observações

- O par também aparece em 1920 com a barra lateral aberta, porque o mínimo é o mesmo dos gráficos.
- Em 1920 os cards ficam mais estreitos: "Ver risco" e "Ver proventos" descem para baixo do título, e os indicadores usam os nomes curtos ("Diversif.", "Volat.", "YoC"). É o comportamento que os componentes já tinham.

## O que ainda sobra em 2560

- "Risco × retorno por classe" e "Maiores altas e quedas" terminam antes do vizinho. Ficam assim por decisão (R-21).
- Em Técnica, "Rentabilidade mensal" termina antes de "Risco × retorno por classe". É a mesma causa.
- Em Técnica, a coluna lateral termina antes do primeiro bloco.

Não conferi no navegador nem medi quadros de novo.
