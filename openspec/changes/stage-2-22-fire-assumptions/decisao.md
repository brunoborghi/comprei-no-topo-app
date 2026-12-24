# Decisão 22 · Meta, cenário e retiradas

## Estado adotado

A meta da carteira é uma referência opcional de leitura. No modelo atual existe um perfil por uid. O campo users/{uid}.fireTarget contém monthlyIncomeBrl, swrPct e revision. Aceitar renda positiva até 1 bilhão de reais por mês, taxa entre 3 e 7 pontos percentuais compatível com o controle Flutter e revisão inteira positiva. O intervalo é um limite de interface, sem significado de recomendação financeira.

O perfil não tinha esse campo na change 20. A ausência ou uma referência inválida mantém o padrão de R$ 8 mil/mês e 4% com identificação explícita. A revisão da meta FIRE é independente de targetRevision das alocações. Não migrar automaticamente preferências, renda histórica ou metas por classe. O cliente não cria nem altera o campo. As regras autorizam manter o campo existente ao atualizar outros dados de perfil.

O simulador inicia a partir da referência e mantém um rascunho em memória na tela. Edição, comparação, mudança de horizonte e restauração não fazem PUT. A restauração retoma o saldo atual e as premissas iniciais. Sair da tela pode descartar o rascunho. A troca de proprietário reinicia o estado. Nenhuma coleção foi criada.

## Alternativa futura · sincronização versionada

Exigir ação explícita de salvar uma meta, autenticação do proprietário e comparação transacional da revisão FIRE, inclusive em dois dispositivos. Separar a meta padrão da carteira de cenários nomeados. Um cenário futuro precisaria registrar versão do método, valores reais ou nominais, moeda, aportes, horizonte, data-base e referência original. Tratar conflito antes de sobrescrever. Avaliar retenção, exportação, limites e custo de leitura antes de autorizar armazenamento. Essa opção está fora da implementação atual.

## Alternativa futura · fase de consumo

A data de alcance é o primeiro cruzamento mensal. A trajetória continua em acumulação e não debita retiradas. A renda mensal indicada é uma equivalência da taxa sobre o saldo projetado. Uma etapa futura de consumo precisa definir frequência e início das retiradas, indexação, impostos, taxas, longevidade, renda externa, sequência de retornos e critérios de esgotamento. Não há motor de desacumulação, garantia de sustentabilidade ou probabilidade de sucesso.

## Reversão

CNT_DISABLE_FIRE=1 suprime o bloco fire da leitura da API sem tocar no perfil ou no livro. O Flutter continua com o cenário local e pode usar a referência padrão em nova abertura. A Web mantém a referência válida do perfil e mostra a indisponibilidade do livro. Preservar as regras de proteção e os clientes com os cálculos corrigidos. Reativar a leitura e conferir revisão, cobertura e proprietário. Não reintroduzir a extrapolação pela quantidade atual como renda recebida.
