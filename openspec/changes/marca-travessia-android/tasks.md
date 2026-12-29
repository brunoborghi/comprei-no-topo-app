# Tarefas

## Feito nesta mudança

- [x] 1. `ic_launcher_foreground.xml`, `ic_launcher_background.xml` e `ic_launcher_monochrome.xml` com a Travessia.
- [x] 2. `ic_splash_brand.xml` com a Travessia.
- [x] 3. `specs/app-branding-and-splash/spec.md` desta mudança.
- [x] 4. `assets/branding/favicon.svg` igual a `web/favicon.svg`, e a regra 08 sem `#120E20`.
- [x] 5. Catálogo: os quatro pesos do logotipo em Fundamentos, Marca.
- [x] 6. `docs/design-system/marca/README.md` e os SVG de origem. `componentes.md`, `tokens.md` e `pendencias.md` atualizados.
- [x] 7. `flutter analyze` e `flutter test`, pelo CI do PR.

## Falta, e precisa de aparelho

- [ ] 8. Conferir o ícone adaptativo nas máscaras do lançador (círculo, quadrado arredondado, gota) num Android 8 em diante.
- [ ] 9. Conferir o ícone temático num Android 13 em diante.
- [ ] 10. Conferir a abertura num Android 12 em diante e num anterior, que usa `launch_background.xml`.

## Desvios

- Os vetores foram escritos sem emulador. A composição foi conferida numa simulação das máscaras circular e quadrada, com a zona segura de 66 dp desenhada.
- O rosa dos vetores é `#FC7182`, o mesmo dos PNG publicados, e não o `pin` do tema (`#FF7686`).
