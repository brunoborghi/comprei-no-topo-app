# Tarefas

## Feito nesta mudança

- [x] 1. `CntBrandMark` desenha a Travessia, sem moldura, com as cores do tema e quatro pesos.
- [x] 2. Movimento de 36 quadros no Flutter e a mesma linha do tempo em `web/index.html`.
- [x] 3. `AuthLoginGate` passa as cores do painel grafite.
- [x] 4. Favicon e ícones de Web, Android e iOS regerados.
- [x] 5. Testes `boot_identity_test.dart` e `loading_host_test.dart` reescritos para o desenho novo.
- [x] 6. `tool/design/literals-baseline.json` atualizado (um raio a menos).

## Falta, e precisa do Flutter

- [x] 7. `flutter analyze` e `flutter test`.
- [x] 8. Regerar as imagens de `test/golden` que mostram a marca (`flutter test test/golden --update-goldens`), a começar por `marca/cnt_brand_mark`.
- [ ] 9. Conferir a marca nas molduras grafite do catálogo (`lib/widgetbook/direcao_cume.dart`), que ainda usam as cores do tema claro.

## Falta, e pede decisão

- [x] 10. Remover `CntColors.brandGradStart`, `brandGradEnd` e `brandPeakDot`, que ficaram sem uso, e republicar o contrato (`flutter test tool/design/publish_tokens.dart`).
- [ ] 11. Ícone adaptativo do Android (primeiro plano, fundo e versão de uma cor), hoje inexistente.
- [ ] 12. Assinatura com o nome alinhada pela tipografia (`design.md`).
- [x] 13. Trocar em `AGENTS.md` a frase "O gradiente fica restrito ao logotipo".
- [x] 14. Alterar o requisito "Elementos de assinatura" em `specs/shell-and-design-system/spec.md` desta mudança. A especificação principal muda no arquivamento.
