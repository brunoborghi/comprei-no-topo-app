## ADDED Requirements

### Requirement: Paginação de movimentos no armazenamento
A API SHALL preservar a ordenação por data decrescente e identificador crescente e os totais de toda a consulta.

#### Scenario: Continuação com datas repetidas
- **WHEN** movimentos da mesma data ocupam mais de uma página
- **THEN** a próxima página continua após o último ID sem repetir ou omitir lançamentos e preserva os meses sem cobertura

#### Scenario: Consulta ou sessão diferente
- **WHEN** um cursor ou exportação é usado para outro titular, período, tamanho, dia civil ou revisão
- **THEN** o servidor recusa a continuação com 409 e o cliente solicita reinício

#### Scenario: Consulta sem equivalência
- **WHEN** faltam totais válidos, há busca ou filtros adicionais, renda, direitos ou exportação
- **THEN** o servidor mede o caminho integral, valida cobertura e aplica as regras completas da E04
