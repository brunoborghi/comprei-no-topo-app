# Simulador FIRE · fase 3

## Comparativo e contrato de cálculo

| Área | Antes | Resultado esperado |
|---|---|---|
| Entrada | Saldo lido uma vez e exemplo de R$ 100 mil | Skeleton oficial na espera inicial, recuperação na falha, aviso com dados anteriores e saldo zero em carteira vazia. O saldo acompanha a carteira até ser editado. |
| Configuração | Faixas fixas e atalho Base diferente da taxa inicial | Valor exato em pt-BR, aporte zero, renda positiva, atalhos de 4,5%, 6,5% e 8,5% e retirada com duas casas. Cancelar preserva o cenário. Restaurar usa saldo atualizado, aporte de R$ 3 mil, renda de R$ 8 mil, retorno de 6,5%, retirada de 4% e 30 anos. |
| Gráfico | Calendário iniciado em 2026 e escala global no zoom | Ano corrente, horizontes de 10, 20, 30 ou 40 anos. A escala considera a janela visível e a meta. O seletor de comparação afeta o gráfico e sua tabela. O resumo mantém os três cenários. |
| Resultado | Prazo sem mês civil e renda sem decomposição | Primeiro mês de alcance, saldos finais e separação entre saldo inicial, aportes e rendimento. O prazo pode ficar fora da janela. |
| Bola de Neve | Risco de misturar datas futuras e moeda da cotação | Recebimentos confirmados nos 12 meses até hoje, preço convertido em reais e alternativa por DY. Sem período verificável e sem DY, a tela omite meta e progresso. |

### Conferência reproduzível

A meta padrão é 8.000 × 12 ÷ 0,04 = R$ 2.400.000. A projeção usa reais de hoje, taxa mensal equivalente a (1 + retorno anual decimal) elevado a 1/12 menos 1 e aporte no fim do mês. O retorno conservador pode ser negativo. Os cenários variam dois pontos percentuais para cada lado. A apresentação arredonda valores monetários em centavos, sem arredondar o saldo a cada mês.

Com saldo zero, aporte de R$ 100, renda desejada de R$ 4, retirada de 4% e retorno real zero, a meta de R$ 1.200 é alcançada no mês 12. A retirada final exibida é saldo final × taxa anual ÷ 12. A simulação continua acumulando após o primeiro alcance. Não modela saques, custos, impostos, sequência de retornos ou longevidade do capital.

## Etapa 2 · lacunas e dependências

- **Histórico de proventos** — confirmar período coberto, completude, liquidação, moeda e valor líquido por evento. Total acumulado isolado não informa renda anual. A aproximação atual usa quantidade de hoje e 12 meses, podendo distorcer posições recentes. Para precisão, solicitar quantidade na data de direito e ajustes por eventos corporativos.
- **Cotações** — explicitar data de referência do câmbio, preço e DY e distinguir cobertura parcial de ausência de pagamento. A estimativa arredonda unidades para cima e não executa compra.
- **Cenários** — configurações locais não alteram a meta compartilhada por Visão Geral e Proventos. Persistência entre dispositivos exigiria contrato versionado por carteira. Modelagem após a aposentadoria precisa de definição de produto. Nenhum endpoint foi alterado.

## Evidência de validação

Aplicação Flutter Web autenticada com Firebase em navegador integrado, sem lançamento ou edição da carteira. Os testes mobile usam viewport emulado. O tema inicial foi restaurado.

| Ambiente | Exercício e resultado |
|---|---|
| 1440 × 900 claro | Conferidos ponto anterior, zoom de seis pontos, tabela e premissas. Em 40 anos, as três colunas permaneceram alinhadas. Histórico sem período ficou sinalizado. |
| 390 × 844 claro | Reprodução e correção de dois cortes no progresso e na composição. Revisados o formulário, cancelamento, comparação desligada e o resultado em 20 anos. |
| 1440 × 900 escuro | Restauração para 30 anos, três curvas e linha de meta. O atalho de 4,5% atualizou a base e o cenário conservador para 2,5%. |
| 390 × 844 escuro | Horizonte de 10 anos com três curvas, tabela de 11 registros incluindo ano inicial, retorno ao gráfico e expansão das premissas. |

A suíte Flutter passou com 1.302 testes. Em widgets, os quatro ambientes cobrem espera, falha e retorno ao estado pronto com estados simulados, renda inválida, valor brasileiro com centavos, saldo manual e restauração. Não houve indução de falha de rede na conta autenticada. A cobertura de domínio inclui retorno zero, aporte no fim do mês, janela de recebimentos e conversão cambial.
