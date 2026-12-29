# Uso gerencial da carteira • 24/12/2026

A comparação com o Investidor 10 serve para investigar diferenças. A tolerância de 1 p.p. é um filtro de investigação. A liberação da leitura depende da existência de uma base útil para cada medida. Esta orientação substitui a restrição anterior de apresentação para o Flutter nesta frente.

## Experiência no Flutter

- Resumo e histórico seguem primaryManagement da revisão. TWR diário e Modified Dietz usam o mesmo conjunto com RDB. A série mensal antiga sem RDB tem identificação própria. Ausência de taxa mantém a lacuna. Dados observados e a auditoria continuam consultáveis.
- Estados Atualizado, Estimado e Indisponível conforme a medida. A avaliação parcial mantém os valores conhecidos e identifica posições pendentes depois dos indicadores. Custo de referência não compõe ganho, peso ou ordem. Privacidade também cobre a cor do resultado.
- A posição por curva explicita a data a partir da qual usa taxa estimada. Origem, datas, contadores e pendências de retorno ficam nos detalhes. Proventos conhecidos e anunciados ficam separados. FIRE admite projeção com dados parciais identificados.
- Risco usa a volatilidade da API quando disponível. A alternativa gerencial anualiza a série de 12 a 36 meses consecutivos fechados de TWR com RDB. Preservar Sharpe, beta e a origem dos dados. Manter regras fiscais, autorização e validação de operações.
- Componentes e temas do Design System CNT. A aplicação web permanece fora do escopo.

## Atualização e qualidade na API

- Reconciliação e mutações consultam a série diária quando há uma base privada. Fechamentos posteriores à data máxima global até ontem em Brasília, até 128 símbolos, janela de um ano, seis consultas simultâneas e orçamento de quatro segundos. Ações BR, FIIs, ETFs, BDRs e ações dos EUA. USD requer PTAX aplicável. DOC excluído por reutilização do símbolo. Sem cripto ou Tesouro nesse complemento. Uma cotação recente não garante que todos os ativos estejam atualizados.
- Cache em memória por instância. Histórico de mercado por uma hora com referência anterior por até sete dias em falhas da fonte. CDI e PTAX usam atualização horária, releitura dos últimos sete dias e nova tentativa em cinco minutos após falha. Reinícios perdem os caches. Escala a zero preservada. Sem tarefa permanente, sem reprocessar a carteira em GET. O limite de tempo pode deixar parte da janela sem atualização.
- Curva de saldo usa a taxa anual de referência já calculada pelo motor por até sete dias corridos após o último CDI. estimatedAfter indica o último dia publicado. Lacuna interna ou ausência total de série continua sem avaliação por essa regra. No TWR e Dietz de controle, o RDB usa o último CDI diário no trecho final de até sete dias, preservando o saldo declarado. O CDI de comparação permanece observado.
- missingCdiDates identifica datas distintas. missing_cdi conta produtos por dia. carried_cdi mede o uso da estimativa. lastQuoteDate e lastPtaxDate indicam a última marca usada e a PTAX aplicada a operações. lastCdiDate indica a última observação disponível. referencePaymentsThrough delimita o uso dos pagamentos privados.
- paymentComparison agrega valores líquidos por símbolo e dia de pagamento dentro da janela privada. Identifica coincidências até R$ 0,01, valores diferentes e grupos exclusivos de cada fonte. Parcelas não são excluídas. O pagamento de referência prevalece na janela e o livro permanece intacto. A contagem não resolve eventos deslocados entre datas.
- conversions opcional no manifesto privado contém pares saleExternalId, purchaseExternalId, day e totalBrl. Exige titular, digest, dia, tipos, quantidades positivas, BRL, ausência de taxas, valores compatíveis e instrumentos distintos. Projeção só para os dois métodos gerenciais da série diária. Anexo gerado fora do Git, sem ativação. O livro e a referência canônica permanecem intactos.

## Evidência local

API Release com 321 testes aprovados. Flutter analyze sem apontamentos e 1.128 testes aprovados na suíte padrão. Os dois casos condicionais foram executados à parte com as capturas sintéticas locais. Os seis testes de stage23_acceptance_test.dart passaram com ACCEPTANCE_BACKUP e ACCEPTANCE_23 habilitados. Não houve nova prova de carga de 20 mil operações.

Reprodução offline do domínio com 1.682 movimentações da revisão 8, cinco saldos, pagamentos de referência e quatro pagamentos posteriores. Acréscimo de 76 preços locais de 23/12 e CDI até 23/12. Em 24/12, uma data ausente e cinco produtos estimados. Os dois cenários, com e sem projeção das oito pernas, produziram 82 taxas mensais pelos dois métodos. Com projeção, o leitor Dart ManagementReport conferiu os 164 acumulados serializados pela API com tolerância de 0,00000001 p.p. O ensaio usou dados locais de mercado e projeção direta das pernas. O carregamento do manifesto e os provedores têm testes separados. Não houve chamada autenticada de produção ou captura visual com a carteira real.

A projeção elevou o TWR de dezembro de 2025 em 0,1102 p.p. e ampliou a distância para o Investidor 10. Manter a investigação dos eventos de dezembro e da virada 2021/22. Os desvios não impedem a leitura gerencial.

## Próximas verificações

1. Testar provedores em ambiente integrado, com latência real e reinício. Medir cobertura por fonte e ativo, sobretudo carteiras com mais de 128 símbolos. Verificar a necessidade de persistir o complemento de cotações.
2. Revisar anexo, versionar manifesto privado, reconciliar e repetir comparação com corte comum. Preservar referência ativa até a validação.
3. Conferir pagamentos em datas diferentes, extrato de RDB e instrumentos com custo prolongado. Validar em dispositivo a sessão autenticada, modo privado e as datas do detalhe após publicação.
