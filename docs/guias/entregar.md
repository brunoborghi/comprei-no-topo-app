# Entregar uma mudança

Para quem vai abrir um PR no app. Ao fim, você sabe o caminho do pedido até o teste e o que o aceite exige.

## Do pedido ao teste

1. Delimite os estados afetados, dados exibidos, titular, critério de saída e comportamento em caso de erro. Para uma correção, escreva o teste que reproduz a falha.
2. Trace a ação da interface até o adaptador. No caminho de volta, traduza o DTO, a unidade, os nulos, a revisão e os erros antes de expor o estado.
3. Preserve rotas, gestos, atalhos, temas, modo de privacidade e contratos. Se o contrato mudar, atualize o OpenSpec antes do código e confira a mesma captura nos dois repositórios.
4. Mude o mínimo de camadas necessário. Registre o resultado e os riscos remanescentes no PR.

## Aceite

Execute os [comandos de validação](../../tool/contracts/README.md). Inclua pelo menos o cenário esperado e a falha que motivou a mudança. Para operações privadas, teste conta A → logout durante operação → conta B, inclusive retornos tardios. Para números financeiros, teste moeda, escala, precisão, período e valores ausentes. Uma nova ocorrência monitorada bloqueia a entrega. Corrija a dependência na origem e inclua um teste de regressão.

Os limites que o verificador cobra estão em [Limites e dependências](../arquitetura/limites-e-dependencias.md). O que a CI roda em cada PR está em [esteira](esteira.md).

Conferido em 2027-01-02.
