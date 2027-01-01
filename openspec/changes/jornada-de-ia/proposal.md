# Proposta: Jornada de IA, a Bússola (app)

## Por quê

A IA do app hoje são três chamadas soltas: a análise do ativo no Raio-X, o resumo do dia no Mercado (com a nota da Travessia) e o mapeamento de colunas na importação. Cada uma nasce de um toque, não guarda nada e não conversa com as outras. O app já tem os dados para dizer muito mais sobre a carteira (pesos, metas, proventos, risco, retornos, compras perto da máxima), mas isso aparece espalhado, como número, sem alguém que aponte o que mudou e mereça atenção.

A Travessia lembra o caminho feito. Falta a peça que aponta para onde olhar agora.

## O que muda

Uma página nova, **Bússola** (`/bussola`), e achados nas telas que já existem. A regra de toda a mudança: **o cálculo acha, a IA narra**. Todo número vem de cálculo do app ou da API. O Gemini escolhe o que é mais relevante e escreve, e nenhum texto dele é exibido sem conferência.

Oito entregas:

1. **Achados.** Detectores em Dart puro leem a carteira já carregada e listam o que merece atenção: concentração, classe fora da meta, provento cortado ou aumentado, renda dependente de um ativo, dois ativos que andam juntos, carteira longe do topo, carteira atrás do CDI, data-com próxima, vacância de fundo em alta, tese em dúvida.
2. **Carta da semana.** Um texto curto por semana, escrito pela IA a partir dos achados e da Travessia, guardado na conta e igual em todos os aparelhos. As cartas anteriores ficam em arquivo.
3. **Antes de comprar.** No formulário de compra, um painel acompanha o que é digitado e mostra o peso depois da compra, o novo preço médio, a distância da máxima e o Magic Number. Sem IA e sem toque a mais.
4. **Tese por ativo.** A pessoa escreve por que tem o ativo. A cada dado trimestral novo, a IA confere a tese contra os fundamentos públicos e marca "De pé", "Em dúvida" ou "Quebrada".
5. **Perguntas.** Seis perguntas prontas respondidas por cálculo, com gráfico, e uma explicação da IA sob demanda. Sem chat livre.
6. **Espelho.** Padrões do histórico de compras, em percentuais e sem julgamento.
7. **E se.** A mesma sequência de aportes no CDI e no Ibovespa.
8. **Balanço em linguagem simples.** O que mudou no último trimestre de uma empresa da carteira, gerado uma vez por ativo e por trimestre para todas as contas.

A página avisa o que é novo só dentro do app: um ponto no item do menu e um caminho na Visão geral. O que já foi visto vale para a conta, em qualquer aparelho. Nenhuma notificação do sistema.

Não há chave para esconder a página: ela aparece desde a primeira onda, e cada aba ainda não ligada diz que não está disponível.

## O que não muda

- Custo zero: só os modelos gratuitos já configurados, com teto diário por titular e teto diário total.
- Nenhum valor em reais e nenhuma quantidade vai para o Gemini. Vão códigos de ativos, percentuais, datas e contagens.
- A IA continua 100% no servidor, e a chave não sai de lá.
- A Travessia, suas regras e seus marcos. Nenhum arquivo de `lib/features/journey` muda.
- A análise do ativo, o resumo do dia e a importação inteligente.
- O banco nomeado do app e suas regras: o que a IA escreve fica no banco da API e chega ao app só por rota.
- Nenhuma recomendação de compra ou venda, em texto de IA ou em frase calculada.

## Impacto

- **Código novo:** `lib/features/insights/` e `lib/app/insights/`.
- **Código alterado:** `AppDestination` e o roteador (um destino a mais), o formulário de lançamento (painel), o Raio-X de Fundamentos (tese e balanço), a Visão geral, Proventos e Risco (um caminho cada), as preferências de voz (os textos calculados têm as duas vozes).
- **Contrato:** rotas novas em `/api/v1/ai`, copiadas da mudança `jornada-de-ia` da API. `firestore-contract.json` não muda.
- **Specs:** capacidade nova `compass-and-insights`; deltas em `assets-and-custom-curves` e `shell-and-design-system`.
- **Dependência:** a mudança de mesmo nome em `comprei-no-topo-api`. A onda 1 do app não depende dela.
- **Revisão visual:** duas paradas para aprovação do titular contra o Cume, descritas em [design.md](design.md), seção 9.

As decisões do titular estão em [decisoes.md](decisoes.md). A ordem de execução está em [tasks.md](tasks.md).
