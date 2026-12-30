# Cume: o movimento como está escrito

## Por quê

O design system descreve o movimento em `docs/design-system/padroes.md`, seção 5 (cinco princípios e 18 situações), e em `tokens.md`, seção 11 (`CntMotion`). A auditoria de 30/12/2026, em [auditoria.md](auditoria.md), leu o código situação por situação:

- **12 situações** estão como descritas, **3** têm diferença (hover, pressionar, tooltip) e **3** estão certas no componente, mas há telas que o contornam (troca de aba, diálogo, gráfico que monta).
- **A preferência "movimento reduzido" do app não alcança o que vem pronto do Material:** página empilhada, abas de Importar/Exportar, calendário, tooltip e a cor dos botões continuam animando.
- **Dois gráficos refazem a entrada** ao trocar de período, o que `graficos.md` proíbe.
- **A escala ao pressionar está em alvos trocados:** botões pequenos encolhem, e linhas de lista não.
- **Dez situações não têm teste do movimento.**

A auditoria foi só leitura de código. Nada foi conferido na tela.

## O que muda

1. **Movimento reduzido vale para tudo.** Nenhuma transição do app, própria ou do Material, anima com a preferência ligada.
2. **Hover em 90 ms em todo alvo** (decisão P-02).
3. **Pressionar:** card e linha de lista encolhem; linha de tabela densa e botão só mudam de cor (decisão P-01).
4. **Tooltip, lista do `CntCombobox` e calendário** abrem com o movimento do sistema.
5. **Importar/Exportar troca o conteúdo direto,** sem deslizar e sem o gesto de arrastar entre abas (decisão P-04).
6. **Gráfico entra uma vez.** A projeção da Independência e o histórico do Focus deixam de reanimar. Treemap, cascata e desvio ganham a revelação única; os demais desenhos próprios ficam registrados como "aparecem prontos" (decisão P-03).
7. **Exceções da Travessia escritas** em `padroes.md` (decisão P-04).
8. **Raio-X com `CntLensFade`** na troca de visão (AT-27).
9. **Testes** de duração, de saída mais rápida que a entrada e de movimento reduzido para as situações sem cobertura.
10. **Documentos alinhados:** diálogo em `base` em `tokens.md` e no comentário do token.

## O que não muda

- Nenhuma regra de negócio, rota HTTP, schema Firestore ou cálculo.
- Nenhum valor de `CntMotion` nem curva. Se uma tarefa pedir um número novo, ela para e vira pergunta.
- A troca de página pelo menu continua imediata.
- O gráfico de velas (TradingView) fica fora.

## Impacto

- **Especificação:** `shell-and-design-system`.
- **Código:** `lib/core/theme`, `lib/core/widgets`, e chamadas em `lib/features/**/presentation` e `lib/app`.
- **Overrides de Categoria A:** gestos e animações registrados em `openspec/flutter-overrides.md` são preservados. A perda do gesto de arrastar em Importar/Exportar está autorizada por P-04 e deve ser registrada lá.
- **Contrato:** `design-tokens.json` só é republicado se um token mudar, o que esta mudança não prevê.
- **Depende de:** `cume-todas-as-telas` mesclada na `main` (PR 114), porque as duas mexem em `lib/core/widgets/cnt_primitives.dart`.
