# Prova de viabilidade em Flutter

Rodada em 27/12/2026 com Flutter 3.50.3 e `fl_chart` 1.3.2, fora do repositório, num pacote vazio.
O resultado é [prova.png](prova.png), gerado pelo próprio motor de desenho do Flutter em teste de imagem.

| Arquivo | O que é |
|---|---|
| [cume_painters.dart](cume_painters.dart) | Os desenhos: cartão superelíptico com realce, valor em dois tamanhos, barras com hachura, gráfico do topo com alfinetes, arte do alfinete em quatro recortes, medidor, mapa de posições, anel de foco |
| [prova_test.dart](prova_test.dart) | O teste que monta a prancha, incluindo os gráficos de linha e de dispersão do `fl_chart` e a tabela mensal |
| [fonte_test.dart](fonte_test.dart) | A conferência da Bricolage Grotesque: algarismos tabulares, três eixos e glifos. Roda com `--dart-define=BRICOLAGE=<caminho do .ttf>`. O arquivo da fonte não está nesta pasta; entra em `assets/fonts` na tarefa 0.1 |
| [pubspec.exemplo.yaml](pubspec.exemplo.yaml) | As dependências do pacote de prova. O nome evita que o Dart o trate como pacote do repositório |

Para repetir: criar um pacote com `flutter create --template=package`, copiar os dois arquivos Dart para `lib/` e `test/`, usar o `pubspec` de exemplo e rodar

```powershell
flutter test --update-goldens --dart-define=FONTS=C:/Dev/cnt-ux/comprei-no-topo-app/assets/fonts
```

Isto é referência, não código de produção: as cores estão fixas e não há tema. O executor reescreve cada desenho sobre os tokens, mas a técnica já está decidida e provada. A leitura dos resultados está em [viabilidade-flutter.md](../viabilidade-flutter.md).
