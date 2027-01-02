# CntFileDrop

Escolha de um arquivo para importar. No navegador do computador, a pessoa também pode soltar o arquivo na área.

![CntFileDrop no tema claro: repouso, lendo, pronto, com erro e a versão do celular só com o botão](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-file-drop-claro.png#only-light)
![CntFileDrop no tema escuro: repouso, lendo, pronto, com erro e a versão do celular só com o botão](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-file-drop-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntfiledrop%2Festados)

## Anatomia

1. **Área tracejada**.
2. **Ícone** da situação.
3. **Texto** e **formatos aceitos**.
4. **Botão** que abre o seletor de arquivos.

## Variantes

| Forma | Quando aparece |
|---|---|
| Área com arraste | No navegador do computador, com `onDrop` |
| Só o botão, na largura toda | No celular, no app instalado ou sem `onDrop` |

A troca é automática. Depois que há um arquivo, a área aparece nas duas formas.

## Estados

| Situação (`status`) | O que mostra |
|---|---|
| `CntFileIdle` | O convite e o botão "Escolher arquivo" |
| `CntFileReading` | O nome do arquivo e uma barra de progresso |
| `CntFileReady` | O nome, o tamanho e o botão "Trocar" |
| `CntFileFailed` | O motivo, em vermelho, e "Tentar outro arquivo" |
| Arquivo sobre a área | Tracejado e fundo violetas. Sem exemplo no catálogo |
| Desabilitado (`onPick` nulo) | O botão esmaece e o arraste não funciona. Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- importar um arquivo por vez.

Não use para:

- texto colado: use [CntTextField](cnt-text-field.md) com mais de uma linha.

O componente não confere o arquivo. Quem usa valida o formato e o tamanho, tanto no arraste quanto no botão.

## Conteúdo

- `formats` lista os formatos como a pessoa os conhece: "CSV, XLSX ou JSON".
- O erro diz o motivo e o que fazer: "O arquivo não tem a coluna Ativo. Exporte de novo e tente."

## Acessibilidade

- **Teclado:** o botão faz tudo o que o arraste faz. A área não recebe foco.
- **Leitor de tela:** anuncia cada mudança: lendo, pronto ou o erro.
- **Alvo de toque:** o do botão.
- **Erro:** tem ícone e texto, além da cor.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `borderControl`, `primary`, `primarySoft`, `negative`, `positive`, `textSecondary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong`, `body`, `caption`.
- [Raio](../../fundamentos/_gerado/radius.md): `card`.
- [Traço](../../fundamentos/_gerado/stroke.md): `hairline`, `emphasis`.
- [Medidas](../../fundamentos/_gerado/size.md): `iconLg`.

## Código

- Componente: [cnt_file_drop.dart](../../../../lib/core/widgets/cnt_file_drop.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntFileDrop(
  formats: 'CSV, XLSX ou JSON',
  status: status,
  onPick: pickFile,
  onDrop: readFile,
)
```

## Relacionados

- `CntProgress`: a barra que aparece na leitura.
- [CntButton](../acoes/cnt-button.md): o botão da área.

Conferido em 2027-01-02.
