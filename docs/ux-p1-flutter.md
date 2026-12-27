# UX P1 · Conferência da carteira no Flutter

Implementação local das três jornadas da [auditoria](auditoria-ux-flutter-2026-12-24.md). Os dados no catálogo são fictícios. Não há alteração de contrato, gravação de dados de teste em conta real ou publicação.

## 1. Descobrir o que falta no patrimônio

Na Visão Geral, [Ver pendências](../lib/features/portfolio/presentation/widgets/portfolio_pricing_gaps.dart) aparece quando ao menos uma posição satisfaz a condição existente hasPricingGap. A contagem e a lista usam a mesma condição. A lista acompanha a carteira enquanto está aberta. A última posição consultada fica selecionada ao voltar.

- No desktop, a lista e o Raio-X usam painéis à direita. No celular, a lista abre em folha inferior e o Raio-X ocupa a tela. A transição usa o componente de posição existente.
- Testar uma posição com preço ausente, outra com câmbio ausente e outra completa. A última deve ficar fora da lista. Simular atualização e falha. A lista de pendências não inclui saldos nem quantidades.
- Referência de comportamento — [notificações acionáveis do Carbon](https://www.carbondesignsystem.com/building-blocks/core/components/notification/guidelines).

## 2. Registrar uma movimentação

No [lançamento](../lib/features/assets/presentation/widgets/quick_composer_sheet.dart), quantidade, taxa da curva e instituição começam vazias em uma nova entrada. A escolha explícita de um produto cadastrado recupera os seus dados. A opção de criar outro limpa os campos do anterior. Taxas de corretagem permanecem separadas da taxa do produto. O resumo apresenta o valor bruto em reais e as taxas em linhas distintas.

- No desktop com espaço suficiente, o formulário padrão mostra um resumo lateral. Em largura reduzida, o total acompanha o teclado quando há altura útil. A revisão de venda permite editar ou cancelar antes de registrar no extrato.
- Testar preço decimal, compra em dólar com total em reais informado, alternância entre produto existente e novo, cancelamento, falha de envio e dois toques seguidos. A revisão não deve emitir uma transação. Salvar a venda registra o movimento na carteira e não envia uma ordem à corretora.
- Referências — [entrada numérica](https://www.carbondesignsystem.com/building-blocks/core/components/number-input/guidelines) e [diálogo de confirmação](https://www.carbondesignsystem.com/building-blocks/core/components/modal/guidelines) do Carbon.

## 3. Conferir um mês de proventos

Em Proventos → Mapa anual, selecionar um mês do pagador. O [detalhe](../lib/features/dividends/presentation/widgets/monthly_income_summary.dart) separa recebido e previsto. “Conferir no extrato” seleciona mês, ano e pagador, substituindo a busca anterior. Remover só o pagador mantém o mês.

| Massa de teste | Resultado esperado sem máscara |
|---|---|
| Nenhum evento, cobertura confirmada | Sem lançamentos neste mês |
| Nenhum evento, cobertura parcial ou desconhecida | Aviso sobre cobertura, sem presumir saldo zero |
| Lançamentos que se compensam | Saldo líquido de R$ 0,00 |
| Ajuste com resultado negativo | Saldo negativo com sinal |
| Pagador apenas com previsão | Previsto, separado do recebido |
| Recebimento e previsão no mesmo mês | Dois valores com rótulos distintos |

O desktop mantém a tabela paginada. No celular, a consulta usa carregamento progressivo e folha inferior. Com privacidade, verificar também a ausência de indicação de sinal por texto ou cor. A classificação utiliza as transações disponíveis e o estado de cobertura informado pela carteira. Não substitui reconciliação externa. Referência — [tabela de dados do Carbon](https://www.carbondesignsystem.com/building-blocks/core/components/data-table/guidelines).

## Widgetbook

Abrir com `flutter run -d chrome -t lib/widgetbook/main.dart`. O catálogo principal passou a 9 grupos, 32 componentes e 50 casos. As [prévias](../lib/widgetbook/portfolio_journey_preview.dart) usam os componentes do produto, com destinos de demonstração no lugar do acesso à conta.

- 03 Formulários → Revisão de movimentação → Compra em dólar ou Venda no extrato.
- 04 Dados financeiros → Patrimônio parcial → Ver pendências.
- 04 Dados financeiros → Proventos por mês → Recebimentos, ajustes e cobertura ou Privacidade.

A matriz dos oito primeiros grupos percorre 45 casos em nove larguras e dois temas com PHASE2_LIMITS. O grupo de filtros tem suíte própria. A renderização a 320 px inclui escala de texto de 200%.

### Capturas de componentes

Estas imagens mostram os casos do Widgetbook em dados fictícios. A página de proventos do catálogo agrupa seis exemplos para comparação e não reproduz o mapa da conta.

[Proventos no desktop](ux-p1/proventos-desktop.png) · [Proventos no celular](ux-p1/proventos-mobile.png) · [Revisão da venda](ux-p1/revisao-venda.png) · [Aviso de pendências](ux-p1/pendencias.png)

## Verificação final

- flutter analyze --no-pub · sem apontamentos.
- flutter test --no-pub --dart-define=PHASE2_LIMITS=true -r expanded · 1.635 aprovações e duas omissões por configuração (ACCEPTANCE_BACKUP e ACCEPTANCE_23). Nenhuma falha.
- flutter build web --release --no-pub --output build/ux-p1-web · compilação concluída.
- Celular e desktop foram exercitados em testes Flutter com dimensões simuladas. As verificações de retorno ao Raio-X usam uma rota de teste. Não houve validação em dispositivo físico ou envio de dados reais. A indicação de cobertura usa o sinal disponível para a carteira, sem certificação mensal independente.
