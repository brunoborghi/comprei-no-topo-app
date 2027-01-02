# 0011. Medição sem valor, quantidade nem texto

Para quem acrescenta um evento. Ao fim, você sabe o que nunca sai do aparelho e por quê.

- **Estado:** em vigor
- **Data:** 2027-01-01

## Contexto e problema

O app não media o próprio uso. Não dava para saber que telas são usadas nem onde a primeira carteira trava. Medir um app de carteira, porém, pode levar o patrimônio da pessoa para um terceiro.

## Opções

- **Google Analytics 4 com um catálogo fechado de eventos.** Escolhida.
- Enviar o texto da busca, como faz o evento recomendado do GA4. Recusada: campo livre pode conter qualquer coisa.
- Enviar a mensagem de erro. Recusada: ela carrega ticker, valor e às vezes a resposta do servidor. Vai o tipo da falha.
- Enviar contagens exatas. Recusada: o número de linhas ou de posições aproxima o tamanho da carteira. Vão faixas.

## Decisão

Nunca saem dinheiro, quantidade, preço, peso, rentabilidade, texto digitado, mensagem de erro, URL, e-mail ou nome. O ticker e a classe do ativo podem sair. A medição vem ligada, com aviso na primeira entrada e uma chave em Minha conta. Só builds de produção medem.

## Consequências

- O Google Analytics passa a saber quais ativos cada identificador de conta consulta e registra. O aviso diz isso, e há um [roteiro para apagar](../guias/medicao.md#apagar-os-dados-de-uma-conta).
- O código dos eventos é gerado do catálogo. Nome escrito à mão ou parâmetro proibido falha na CI.
- Toda proposta responde à seção "Medição", mesmo que seja para dizer que não mede nada.
- Perguntas sobre valor não têm resposta na medição, de propósito.

## De onde veio

- [Medição de produto, proposta](../../openspec/changes/medicao-de-produto/proposal.md).
- [Decisões](../../openspec/changes/medicao-de-produto/decisoes.md): D3, D4, D5, D8, T5, T6 e T7.
- [Regra 10](../../.agents/rules/10-product-analytics.md) e [AGENTS.md](../../AGENTS.md), seção 4, invariante 8.

Conferido em 2027-01-02.
