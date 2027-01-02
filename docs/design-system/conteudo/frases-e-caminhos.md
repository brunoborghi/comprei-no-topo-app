# Frases de abertura e caminhos

Para quem escreve o começo de uma tela. Ao fim, você sabe compor a frase que a abre e escolher para onde ela leva.

## Frase de abertura

Cada página abre com uma frase tirada dos dados dela. Ela responde "e aí, como está?" antes do primeiro número. Quem mostra é [CntLeadLine](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntleadline%2Festados), e o texto sai de [cnt_leads.dart](../../../lib/core/utils/cnt_leads.dart).

| Tela | Exemplo |
|---|---|
| Visão geral | 2,7% abaixo do topo de R$ 12,5 mil, há 61 dias. |
| Meus ativos | Ações BR é a maior classe, com 43,5% da carteira. |
| Proventos | Renda em todos os meses de 2026, 23,5% acima de 2025. |
| Pendências | 2 itens a conferir e 1 em atualização automática. |
| Imposto de Renda | Em 2025, 1 mês com DARF a pagar e 1 a conferir. |

### Regras

- **Descreve, nunca aconselha.**
- **Uma frase por tela, e não por bloco.** O bloco tem título curto.
- **Um trecho em destaque**, no máximo: o que a pessoa leria se lesse só isso.
- **Termina com ponto.**
- **Sai dos dados que a tela já tem.** Não faz consulta nova.
- **Sem dado, não há frase.** A função devolve `CntReadout.none`, e o espaço some. Não escreva "sem dados" ali.
- **Dado incompleto não vira conclusão.** Enquanto os eventos carregam, não se diz que nada foi pago.
- **Em falha e em carteira vazia** vale o [estado](../padroes/estados.md) da tela.
- **Com valores ocultos** sai só o que a [máscara](valores-ocultos.md) cobre. O resto da frase fica, se ainda fizer sentido.
- **Manchete de notícia** leva o rótulo "Gerado por IA" quando foi a IA que a escreveu.

Na carga, `CntLeadLine.waiting()` guarda a altura, para a página não pular.

A função recebe a leitura pronta e devolve o texto. Ela é Dart puro, com teste, e não conhece a tela. Chame-a de um seletor ou de um modelo, e não do meio do desenho.

Duas áreas guardam o texto na própria pasta, por terem gramática própria: a Bússola, em [insights/presentation/copy](../../../lib/features/insights/presentation/copy/), e a Travessia, que abre com uma nota.

## Caminhos

Caminho é um link para outra tela que nasce de um dado desta. O bloco se chama "Caminhos" e usa [CntPathList](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntpathlist%2Festados). O texto sai de [cnt_paths.dart](../../../lib/core/utils/cnt_paths.dart).

| Caminho | Leva a | Aparece quando |
|---|---|---|
| ITSA4 é 34% da carteira | Raio-X do ativo | A maior posição chega a um quarto da carteira |
| FIIs pagam 58% da renda | Proventos por classe, na mesma tela | Uma classe paga metade da renda ou mais |
| Ações BR está 9 p.p. acima da meta | Metas | O desvio chega a 5 p.p. |
| 2 compras em travessia | Topos, na Travessia | Há ao menos uma |
| Dezembro tem DARF a pagar | O mês, na mesma tela | Há imposto a pagar em outro mês |

Os limites são constantes no começo do arquivo.

### Regras

- **Até três**, do mais ao menos importante.
- **O texto é o fato, e não o convite.** "FIIs pagam 58% da renda", e não "Veja seus proventos por classe".
- **Só percentual, data, contagem e código.** Nenhum caminho cita dinheiro: todos funcionam com os valores ocultos.
- **Não aparece** quando falta o dado, quando não há como abrir o destino ou quando ele já está à vista. Tela desligada pelo administrador também tira o caminho.
- **Fica logo depois dos indicadores.** No Mercado, a partir de 1200 px, vai ao lado da busca, para não tirar altura do gráfico.

A Travessia usa outro título, "Próximos passos".

## Criar uma frase ou um caminho

1. Escreva a função em `cnt_leads.dart` ou `cnt_paths.dart`, com um exemplo no comentário.
2. Teste o singular, o zero, o dado ausente e os valores ocultos.
3. Leia em voz alta. Se soa como relatório, encurte.

Conferido em 2027-01-02.
