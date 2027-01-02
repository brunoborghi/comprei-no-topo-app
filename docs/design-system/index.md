# Design System

Para quem desenha, escreve ou programa uma tela do Comprei no Topo. Ao fim, você sabe onde está cada regra e por onde começar.

## O que é

O conjunto de cores, letras, medidas, componentes e padrões das telas do produto, na Web, no Android e no iOS. O nome da identidade é Cume. O desenho vem da [marca](fundamentos/marca.md): a linha do patrimônio, o alfinete da compra e o nível do topo tracejado.

As páginas descrevem o que existe no código. Se as duas coisas divergirem, vale o código, e a página precisa ser corrigida.

## Princípios

1. **O papel antes do valor.** Peça `card`, `label` ou `x4`. O valor muda com o tema, a largura e a preferência da pessoa.
2. **A cor nunca fala sozinha.** Ganho, perda e aviso levam também sinal, seta ou texto.
3. **Um destaque por tela.** Um valor principal e, por região visível, uma ação principal.
4. **Plano por padrão.** Só o que flutua tem sombra.
5. **O movimento explica.** Ele mostra de onde algo veio, e some para quem pede menos movimento.
6. **O que se repete vem do sistema.** Antes de desenhar, procure no catálogo.

## Por onde começar

| Você quer | Comece por |
|---|---|
| Conhecer a identidade | [Marca](fundamentos/marca.md), [Cor](fundamentos/cor.md) e [Tipografia](fundamentos/tipografia.md) |
| Montar uma tela | [Espaço](fundamentos/espaco.md) e, depois, [Criar uma tela](../guias/nova-tela.md) |
| Ver um componente funcionando | [O catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/), com tema, largura, densidade e valores ocultos à escolha. Abre sem conta e usa dados de exemplo |
| Saber o nome de um termo | [Glossário](../produto/glossario.md) |

## Como as páginas se organizam

### Fundamentos

As decisões que valem para tudo. Cada página explica os papéis e leva às tabelas de valores.

| Página | Responde |
|---|---|
| [Cor](fundamentos/cor.md) | Que cor usar em fundo, texto, borda, significado e dado |
| [Tipografia](fundamentos/tipografia.md) | Que estilo usar em cada texto e número |
| [Espaço](fundamentos/espaco.md) | Que vão, que altura e em que largura o layout muda |
| [Raio e traço](fundamentos/raio-e-traco.md) | Que canto, que espessura e como é o foco |
| [Profundidade](fundamentos/profundidade.md) | O que tem sombra |
| [Movimento](fundamentos/movimento.md) | Que duração e que curva |
| [Ícones](fundamentos/icones.md) | Que desenho, em que tamanho e com que nome |
| [Marca](fundamentos/marca.md) | Como usar o símbolo e o nome |

### Componentes

Uma página por componente, na pasta da família dele, dentro de `componentes/`: ações, entrada, navegação, dados, superfície, retorno, camadas e marca. Cada uma traz a imagem nos dois temas, as variantes, os estados, quando usar e a acessibilidade. Um exemplo completo: [CntButton](componentes/acoes/cnt-button.md).

### Gráficos

Uma página por gráfico, em `graficos/`, com os conjuntos de dados com que ele foi testado. Um exemplo completo: [CntSummitChart](graficos/cnt-summit-chart.md).

### Padrões, conteúdo e acessibilidade

Como as peças se juntam numa tela, como o produto escreve e o piso de acessibilidade ficam em `padroes/`, `conteudo/` e `acessibilidade.md`.

## De onde vêm os valores

O tema do Flutter, em [lib/core/theme](../../lib/core/theme), é a origem. Dele sai o contrato [design-tokens.json](../../openspec/contracts/design-tokens.json), e do contrato saem as tabelas de `fundamentos/_gerado/`. Não edite o contrato nem as tabelas à mão.

Depois de mudar um token:

1. Publique o contrato: `flutter test tool/design/publish_tokens.dart`.
2. Refaça as tabelas: `node tool/docs/ds_tokens.cjs --update`.
3. Corrija a página do fundamento, se o papel mudou.

## Escrever a página de um componente

1. Copie o [modelo](_modelo-componente.md) para a pasta da família, com o nome do componente em minúsculas e hífens: `CntKpiCard` vira `componentes/dados/cnt-kpi-card.md`. Gráfico vai direto em `graficos/`.
2. Escreva com o arquivo do componente e a história abertos.
3. Rode `node tool/docs/ds_check.cjs` e `node tool/docs/links_check.cjs`.

Conferido em 2027-01-02.
