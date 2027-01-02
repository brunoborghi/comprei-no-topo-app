# Formulários

Para quem desenha ou programa uma tela em que a pessoa preenche algo. Ao fim, você sabe ordenar os campos, quando mostrar um erro e onde pôr os botões.

![Registro de uma movimentação no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/telas/registro-390.png)

## Campos

- **Uma coluna.** Dois campos lado a lado só quando formam um par: quantidade e preço, de e até.
- **Rótulo acima, sempre à vista.** O exemplo dentro do campo não o substitui. Só a busca pode ficar sem rótulo visível, e mesmo assim o leitor de tela o recebe.
- **O opcional é marcado**, com "(opcional)". O obrigatório não leva asterisco.
- **Valor inicial que poupa toque:** a data de hoje já vem no Registro. O que o app sugere e pode não servir, como o preço atual, fica num botão junto do campo.
- **Ajuda e erro ocupam a mesma linha**, abaixo do campo.

Todos usam a moldura de [CntFieldWell](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntfieldwell%2Festados). Escolha pelo que se digita:

| O que se informa | Componente |
|---|---|
| Texto | [CntTextField](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcnttextfield%2Festados) |
| Número | [CntNumberField](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntnumberfield%2Festados): alinha à direita, formata ao sair do campo, e as setas somam um passo |
| Data | `CntDateField` |
| Uma opção de uma lista | `CntSelectField` |
| Um valor numa faixa, sem precisão | `CntSliderField` |
| Busca | `CntSearchField`: espera 300 ms depois da última tecla. Enviar ou limpar aplica na hora |

A altura dos campos vem da [densidade](../fundamentos/_gerado/density.md). No celular, o campo tem altura de toque.

## Erros

1. O campo é conferido ao sair dele e ao enviar. Nunca enquanto a pessoa digita, a não ser para tirar um erro já corrigido.
2. No Registro e em Produtos, campo vazio só é cobrado ao enviar.
3. O texto diz como corrigir, sem culpar: "Informe uma quantidade maior que zero".
4. Ao enviar com erro, o foco vai ao primeiro campo inválido, e a tela rola até ele. É o que `focusInvalidField` faz.

## Botões

[CntActionBar](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntactionbar%2Festados) posiciona as ações:

- no computador, a principal fica à direita;
- sem largura para todas, elas empilham, com a principal no topo;
- cancelar é sempre o botão mais discreto;
- a ordem do teclado e do leitor de tela começa pela principal.

Durante o envio, o botão espera e os campos ficam bloqueados. Ver [Depois de uma ação](estados.md#depois-de-uma-ação).

## Fechar sem salvar

Painel, folha e diálogo com alteração pendente perguntam "Descartar alterações?", com "Descartar" e "Continuar editando". Informe o que mudou em `unsaved` ao abrir a camada.

Editar com os valores ocultos não faz sentido: a pessoa não vê o que altera. Nesse caso a tela mostra o [vazio `masked`](estados.md#vazio).

Conferido em 2027-01-02.
