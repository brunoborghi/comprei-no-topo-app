# Estados

Para quem desenha ou programa uma região que depende de dado. Ao fim, você sabe o que mostrar quando o dado não chegou, não existe, falhou ou está velho.

Toda região com dado do servidor tem os estados abaixo desenhados. Nenhum vira texto solto nem espaço em branco.

| Estado | O que a pessoa vê | Componente |
|---|---|---|
| Primeira carga | A forma do que vem | [CntAreaSkeleton](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntareaskeleton%2Festados), [CntShapedSkeleton](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntshapedskeleton%2Festados) |
| Falta só uma parte | O resto pronto, e o esqueleto na parte | [CntPending](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntpending%2Festados) |
| Atualização | O dado anterior e um sinal discreto no topo | `CntRefreshMark` |
| Vazio | Por que está vazio e o que fazer | [CntEmptyState](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntemptystate%2Festados) |
| Falha sem dado | O que não carregou, a causa e "Tentar de novo" | [CntLoadFailure](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntloadfailure%2Festados) |
| Falha com dado antigo | O dado, com o aviso de que é antigo e de quando | `CntLoadFailure` com `stale` |
| Sem conexão | O aviso, com os dados em cache à vista | [CntOfflineNotice](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntofflinenotice%2Festados) |
| Valores ocultos | A estrutura com máscaras | [Valores ocultos](../conteudo/valores-ocultos.md) |

## Carregando

- O esqueleto espera 300 ms antes de aparecer. Resposta rápida não pisca.
- Depois que aparece, fica ao menos 400 ms.
- Ele tem a forma e a altura do conteúdo. Nada pula quando o dado chega.
- Atualizar não apaga o que já está na tela.
- Cada superfície mostra um só sinal de atualização, mesmo com várias leituras em curso.

## Vazio

O título diz o estado, e a frase diz o próximo passo. O tipo escolhe o ícone e a ação:

| Tipo | Quando | Ação |
|---|---|---|
| `first` | Primeiro uso: ainda não há nada | A que cria o primeiro item |
| `filtered` | Há dados, mas o filtro não deixou nenhum | "Limpar filtros" |
| `done` | A lista terminou, e isso é bom | Nenhuma |
| `unavailable` | A fonte não oferece esse dado | Outro caminho, se houver |
| `masked` | O conteúdo só existe com os valores à vista | "Mostrar valores" |

O tamanho acompanha o lugar: página, seção ou uma linha. A carteira sem nada tem componente próprio, [CntEmptyPortfolioState](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntemptyportfoliostate%2Festados).

## Falha

- O título cita o que falhou, com o artigo: "Não foi possível carregar os proventos".
- A causa vem de `CntFailureCopy`, em [cnt_failures.dart](../../../lib/core/copy/cnt_failures.dart). O texto do servidor nunca chega à tela: ele pode citar a infraestrutura.
- "Tentar de novo" está sempre lá, quando tentar de novo pode resolver.
- Falhou uma parte? O aviso cita a parte e não diz que o resto está desatualizado.
- Dado antigo nunca aparece como atual. O aviso diz a data e a hora da última leitura.

## Sem conexão

O app não fica testando a rede. Ele olha o resultado das consultas que já faz: uma falha de rede liga o aviso, e a primeira resposta do servidor o desliga. Lentidão não conta.

Na tela da carteira, `PortfolioReadNotice` junta a falta de conexão e a leitura que falhou. Aparece um aviso só, com uma nova tentativa.

## Depois de uma ação

- O botão entra em espera e mantém a largura: "Salvando…".
- Passou de 4 segundos? Uma linha diz o que está acontecendo, com `busyMessage` de [CntActionBar](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntactionbar%2Festados).
- O resultado vem num aviso flutuante: "Compra de ITSA4 registrada.". Ele fica 5 segundos, ou 8 quando é erro ou traz uma ação.
- Registrar uma movimentação oferece "Desfazer" no aviso.
- Apagar pede confirmação num diálogo que diz o que será apagado. O botão repete o verbo: "Excluir".

## Relacionados

- [Página e primeira dobra](pagina.md): onde o aviso fica.
- [Acessibilidade](../acessibilidade.md): o que o leitor de tela anuncia.

Conferido em 2027-01-02.
