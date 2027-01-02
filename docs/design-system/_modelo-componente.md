# Modelo de página de componente

Para quem escreve uma página de `componentes/` ou de `graficos/`. Ao fim, você sabe o que cada seção traz e o que o verificador cobra.

## Como usar

Copie o bloco abaixo e troque o que está entre `<` e `>`. `node tool/docs/ds_check.cjs` confere o título, as duas imagens, o link do catálogo, as seções obrigatórias e se todo `Cnt*` citado existe. Quando falta um endereço, ele escreve o endereço certo na mensagem: copie dali.

- **Obrigatórias:** a frase de abertura, as imagens, o link, Anatomia, Variantes, Quando usar e quando não usar, e Acessibilidade.
- **As outras** só entram quando há o que dizer. Seção vazia é omitida.
- **Gráfico:** "Conjuntos de dados" no lugar de "Variantes".
- **Peças da mesma prancha** (`covers` na história) são citadas nesta página e não têm página própria.
- **Parâmetro não vira tabela.** A lista está no arquivo do componente. A página diz quando usar cada um.
- **Valor de token não é copiado.** A página diz o nome e aponta para a tabela gerada.
- **Comportamento que a prancha não mostra** só entra se estiver no código, com a ressalva "sem exemplo no catálogo".

As duas imagens são a mesma prancha. No site aparece só a do tema em uso, por causa de `#only-light` e `#only-dark`. No GitHub aparecem as duas.

## Modelo

````markdown
# <CntNome>

<Para que serve, em até duas frases. Comece pelo que a pessoa vê.>

![<CntNome> no tema claro: o que a prancha mostra](https://brunoborghi.github.io/comprei-no-topo-app/img/<familia>/<cnt-nome>-claro.png#only-light)
![<CntNome> no tema escuro: o que a prancha mostra](https://brunoborghi.github.io/comprei-no-topo-app/img/<familia>/<cnt-nome>-escuro.png#only-dark)

[Abrir no catálogo](<endereço que o verificador mostra>)

## Anatomia

1. **<Parte>:** <o que é>.

## Variantes

| Variante | Quando escolher |
|---|---|

## Estados

| Estado | O que muda |
|---|---|

## Quando usar e quando não usar

Use para:

- <situação>

Não use para:

- <situação>: use [<Outro>](<página>).

## Conteúdo

- <regra do texto que vai nele>

## Acessibilidade

- **Teclado:** <teclas e foco>.
- **Leitor de tela:** <o que é lido>.
- **Alvo de toque:** <tamanho>.
- **Contraste e escala:** <o que foi conferido>.

## Tokens

<Nomes, com link para a tabela gerada.>

## Código

- Componente: [<arquivo>.dart](<caminho relativo até lib/core/widgets>)
- História: [<arquivo>.dart](<caminho relativo até lib/widgetbook/stories>)

```dart
<até dez linhas>
```

## Relacionados

- [<Outro>](<página>): <a diferença>.

Conferido em AAAA-MM-DD.
````

Conferido em 2027-01-02.
