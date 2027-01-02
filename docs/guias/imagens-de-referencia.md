# Atualizar as imagens de referência

Para quem mudou o desenho de um componente, ou viu o job `Reference Images` falhar. Ao fim, as imagens versionadas mostram o desenho novo e a CI passa.

Cada componente tem duas imagens, no tema escuro e no claro, em `test/golden/<família>/<componente>/`. O texto aparece em blocos, para a imagem não depender do sistema. A comparação não tolera diferença: um pixel falha.

## Pré-requisito

- `gh` autenticado, com permissão de disparar workflows no repositório.
- O código já enviado ao ramo do PR.
- A mudança de desenho é intencional. Se não é, corrija o código: a imagem está certa.

As imagens que valem são as do Linux da CI. No Windows e no macOS a borda sai diferente. Não versione imagem desenhada na sua máquina.

## Passos

1. Confira se todo componente tem história e imagem:

   ```bash
   node tool/design/catalog_check.cjs
   ```

   Componente novo aparece aqui sem imagem. O passo 2 a cria.

2. Peça o redesenho no ramo. O workflow leva de dois a três minutos:

   ```bash
   gh workflow run update-goldens.yml --ref <ramo do PR>
   gh run list --workflow update-goldens.yml --branch <ramo do PR> --limit 1
   gh run watch <execução>
   ```

3. Baixe as imagens que mudaram. Sem artefato, nenhuma mudou:

   ```bash
   gh run download <execução> -n reference-images -D build/imagens
   ```

4. Abra cada imagem e compare com a versionada. Aprove uma a uma.
5. Copie, faça o commit e envie:

   ```bash
   cp -r build/imagens/. .
   git add test/golden web/share.png
   git commit -m "test(golden): atualiza as imagens de <componente>"
   git push
   ```

O workflow só lê o repositório. Quem grava é você.

## Ver com o texto real

Para conferir o desenho na sua máquina, com as letras no lugar dos blocos:

```bash
flutter test --update-goldens --dart-define=GOLDEN_TEXT=true --tags golden test/golden
```

As imagens com texto saem em `build/golden`. O comando também regrava as versionadas: descarte essa parte com `git restore test/golden web/share.png`, desde que não haja ali alteração sua ainda sem commit.

## Widget do Android

O widget da tela inicial tem imagens próprias, em `android/app/src/test/golden`, comparadas pelo job `Android Widget Tests`. Quando ele falha, o artefato `widget-golden-diff` traz as imagens como a CI as desenha.

## Como conferir

- `node tool/design/catalog_check.cjs` termina sem problema.
- No PR, o job `Reference Images` fica verde. Se falhar, o artefato `golden-diff` traz as diferenças.

As causas mais comuns de falha estão em [esteira](esteira.md#diagnóstico-de-02012027).

Conferido em 2027-01-02.
