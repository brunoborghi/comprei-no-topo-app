# Controles de arquitetura e desempenho após a E10

## Objetivo

Preservar os contratos v1, os [overrides](../../../flutter-overrides.md) e os fluxos de usuário durante a decomposição das telas. Não alterar a carteira, o esquema de dados nem a publicação.

## Cenários verificáveis

1. Ao abrir Explorar, Raio-X, Proventos, Risco, Mercado, a navegação, o compositor ou a visão geral, os controles mantêm ação, estado, acessibilidade, privacidade e limites de sessão. O catálogo cobre temas e larguras. A troca de seleção afeta os componentes assinantes.
2. Uma resposta de CVM ausente preserva a cotação no comparador. Uma falha permite nova tentativa. O cancelamento da importação impede resposta antiga de concluir a nova tentativa. O histórico usa a mesma paginação da API.
3. Ao desmontar um gráfico, remover a assinatura e descartar a referência do iframe. A troca de conta não reutiliza dados particulares. A prévia e o encerramento dos editores preservam os controladores até o fim da animação.
4. Um XLSX sintético exportado antes e depois deve produzir as mesmas cinco abas e valores. CSV e PDF permanecem disponíveis. O catálogo de desenvolvimento não entra no grafo compilado do aplicativo.
5. O verificador bloqueia dependência direta do localizador em apresentação, controles proibidos, cor literal em widgets de núcleo, análise relaxada e alterações na referência vazia. Ver [roteiro e limites](../../../../docs/e10.md).
