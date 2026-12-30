# Achados, Onda 4 (telas e detalhes)

30/12/2026. Tarefas 4.1 a 4.5.

## Conferir

- **Trocar de ativo já não animava no app.** A auditoria leu a chave do `AnimatedSwitcher`, que incluía o código. Mas o Raio-X desmonta o corpo até o perfil do outro ativo ser pedido, e a Tabela cria outro Raio-X por ativo. Sem a mudança, o teste "trocar de ativo não anima" já encontra uma versão só das abas, e falha apenas por não achar `CntLensFade`: é proteção, e não prova de defeito.
- **O realce do número dura mais que a rolagem.** Os algarismos param em `base` (mais `digitStep` por casa), e o fundo some em `deliberate`. Se outro valor chega nesse intervalo, o realce recomeça, como antes.

## O que mudou

| Tarefa | Antes | Agora |
|---|---|---|
| 4.1 Raio-X, troca de visão | `AnimatedSwitcher`: duas versões na tela por 220 ms, abas recriadas | `CntLensFade`: uma versão, as mesmas abas. A troca continua a abrir a aba da visão |
| 4.2 Volta ao alto no Mercado | `deliberate` | `slow` |
| 4.3 Realce do número | O tempo da rolagem | `deliberate` |
| 4.4 Logo, `CntLensFade` e opacidade do alfinete | Linear | `enter` |

## Escolhas sem decisão escrita

- **`enter` nos três esmaecimentos.** `tokens.md` a define como a curva do que entra, e nos três casos algo aparece. Nenhum ficou sem curva do tema, então não há pergunta. A queda do alfinete continua em `Curves.easeOutBack`.

## Continuam lineares

Fora do pedido de 4.4 ou dos arquivos desta onda:

- O fundo do realce de `CntRollingNumber` e a opacidade da onda de `CntEndDot` (`paintRipple`).
- `dropIn`, em `cnt_journey_pin.dart`: a queda usa `easeOutBack`, e a opacidade é linear. É o mesmo caso de `CntPin`.
- O divisor do painel, em `cnt_layers.dart`, citado na auditoria 4 (arquivo da Onda 2).

## Imagens de referência

Nenhuma muda. As histórias são gravadas com movimento reduzido. Comparadas no Windows com e sem o código da onda: as mesmas 88 falham nas duas versões, com imagens idênticas byte a byte, e as demais passam nas duas.

## Não conferido

O app em execução, no Chrome ou em aparelho. A conferência na tela é da Onda 5 (5.4).
