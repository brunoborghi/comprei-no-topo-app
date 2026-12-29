# Travessia 1: motor de marcos e retrospectiva do ano

Primeira de cinco mudanças (`travessia-1` a `travessia-5`). Cada uma se aplica sozinha, nesta ordem.

## Por quê

O responsável quer uma jornada gamificada que dê personalidade ao produto (decisão de 28/12/2026). A moldura aprovada é a **Travessia**: a história do investidor contada como marcos na linha do patrimônio, o mesmo grafismo da marca (a linha, o alfinete, o nível do topo). Sem pontos, níveis, medalhas ou ranking.

Três regras de produto valem para as cinco mudanças:

1. **Premia comportamento, nunca resultado nem giro.** Marco é tempo, constância e paciência. Nenhum marco nasce de rentabilidade alta ou de quantidade de operações.
2. **Ele lembra, fala pouco e não comemora dinheiro.** Os textos funcionam com os valores ocultos.
3. **O humor é tempero.** Cada texto tem a versão seca (padrão) e a descontraída, escolhida pela preferência "Tom descontraído" que já existe (`CntVoice`).

Quase tudo sai do histórico que o app já tem, então os marcos são retroativos: no primeiro acesso a pessoa já encontra os seus.

## O que muda

1. **Motor de marcos.** Serviço puro em Dart que lê a carteira já carregada e devolve a lista de marcos. Nesta mudança: início, primeiro provento, novo topo do patrimônio, mês recorde de proventos e aniversários.
2. **Página Travessia** (`/travessia`), nova entrada da navegação, com a **Retrospectiva** do ano escolhido e a lista de marcos daquele ano.
3. **Compartilhar a retrospectiva** como imagem, só com percentuais e contagens.
4. **Textos nas duas vozes** em `CntVoiceCopy`.

## O que não muda

Contrato HTTP, schema Firestore, tokens visuais, cálculo de qualquer indicador existente, os quatro momentos de `showCntMoment`, a Visão geral, o Raio-X. Nenhuma chamada de rede nova: a página usa só a leitura da carteira que já está em memória.

## Impacto

Nova funcionalidade `lib/features/journey/`, um destino a mais na navegação (13), novos textos em `lib/core/copy/cnt_voice.dart`, nova capacidade OpenSpec `journey-and-milestones`, testes de contagem de destinos.

## Direção visual

A aparência foi definida em um protótipo aprovado pelo responsável e está em `direcao-visual.md`. Ela pede componentes novos no design system e uma etapa de aprovação visual antes do motor (`tasks.md` 0).
