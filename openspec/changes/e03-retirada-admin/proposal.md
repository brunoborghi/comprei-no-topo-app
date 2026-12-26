# E03 · Encerrar as duas entradas administrativas sem consumidor independente

## Motivo

O painel de conciliação manual de proventos e a central de arquivos históricos deixaram de fazer parte do produto. O carregamento de Mercado também consulta o status dos arquivos sem exibir o resultado nessa tela.

## Entrega

O Flutter mantém a administração restrita e o diagnóstico da API. As duas interfaces, as dependências exclusivas e a consulta automática ao status de arquivos saem do cliente. Clientes antigos recebem 410 nas operações encerradas depois da autorização. O histórico de fontes escolhidas, os eventos publicados e as consultas de diagnóstico ficam preservados.

A entrega mantém importação e exportação pessoais, ajustes do investidor, reconciliação da carteira, leituras de séries e tarefas automáticas. Não há migração nem exclusão de dados.
