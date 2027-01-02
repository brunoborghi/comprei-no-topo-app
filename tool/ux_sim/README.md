# Simulação para revisão de UX

Roda o app real com sessão, Firestore e API fictícios. Serve para revisar telas sem conta nem dados pessoais. Não faz parte do app publicado e recusa qualquer API que não seja `localhost`.

```powershell
flutter build web --release -t tool/ux_sim/main.dart -o build/ux-sim --dart-define=API_BASE_URL=http://localhost:7391
```

```powershell
node tool/ux_sim/server.cjs 7391 build/ux-sim
```

Abrir `http://localhost:7391/?theme=light&scale=200#/visao-geral`.

- `theme`: `light` ou `dark`.
- `scale`: 100 a 200.
- Situação dos dados: abrir `http://localhost:7391/__cenario?nome=parcial` e recarregar o app. Valores: `completo`, `parcial`, `vazio`, `erro` e `lento`.

As escritas respondem 501. O modo rua vem desligado, sem avisos e sem fechamentos da Travessia. Preços, rentabilidades e valores fiscais são inventados e não servem para conferir cálculo.

As velas passam pelos preços das duas compras fictícias de cada ativo: a primeira num vale e a segunda num pico. As ações brasileiras têm dez exercícios de resultados, com um ano sem dado e um de prejuízo.
