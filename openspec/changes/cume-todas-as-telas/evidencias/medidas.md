# Medidas

## Quadros na Web em 2560, antes das ondas de área (tarefa 1.14)

29/12/2026, no fim da onda 1: nenhuma tela usa a largura total ainda. Compilação `--release` de `tool/ux_sim` com dados fictícios, Chrome sem janela, 2560 por 900, tema escuro, leitor de tela desligado, 60 Hz, Windows. Três execuções seguidas.

Rolagem de 2.500 px para baixo e de volta, a 2.000 px/s, com o conteúdo parando no fim quando é menor. "Trabalho" é o tempo do quadro no processador, sem a GPU. Batida perdida é um intervalo da tela acima de 25 ms.

| Tela | Batida mediana | Trabalho p95 | Maior quadro | Batidas perdidas |
|---|---|---|---|---|
| Visão geral | 16,7 ms | 4,3 · 3,8 · 4,0 ms | 4,5 · 4,1 · 4,8 ms | 0 · 0 · 0 |
| Meus ativos, lista de 13 | 16,7 ms | 4,4 · 3,8 · 3,8 ms | 6,7 · 4,8 · 4,5 ms | 0 · 0 · 0 |
| Raio-X, visão Fundamentos | 16,7 ms | 5,7 · 5,5 · 5,9 ms | 6,3 · 6,4 · 6,3 ms | 0 · 0 · 0 |
| Mercado, fora do gráfico | 16,7 ms | 3,9 · 4,0 · 4,0 ms | 4,2 · 4,3 · 4,7 ms | 0 · 0 · 0 |
| Proventos | 16,7 ms | 7,2 · 7,2 · 7,1 ms | 37,9 · 37,6 · 35,8 ms | 1 · 1 · 1 |

- **As cinco telas rolam a 60 por segundo.**
- **Proventos perde uma batida por passada**, quando um bloco entra na tela pela primeira vez. É o quadro de 40 a 46 ms que `docs/design-system/pendencias.md` já registra em 1440.

**Não medido:** Meus ativos em "Por classe" e a Tabela, ponteiro sobre gráfico, abertura do Raio-X, Android, iOS, Safari, Firefox, máquina lenta e leitor de tela ligado.

Para repetir na tarefa 16.5, compile como em `tool/ux_sim/README.md`, crie uma pasta para o perfil do navegador e rode da raiz:

```powershell
node openspec/changes/cume-todas-as-telas/evidencias/medir-quadros.cjs C:/caminho/da/pasta
```
