import 'package:comprei_no_topo_app/core/utils/formatters.dart';

/// Shared formatting and static reference links for Tax Report widgets.
abstract final class TaxFormatHelpers {
  static const List<String> shortMonths = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];

  static const List<String> fullMonths = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  static const Map<String, String> rfbLinks = {
    'Manual do ReVar':
        'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/manual',
    'Apurar com o ReVar':
        'https://www.gov.br/pt-br/servicos/apurar-imposto-sobre-renda-variavel',
    'Emitir DARF na Receita':
        'https://www.gov.br/pt-br/servicos/emitir-darf-para-pagamento-de-tributos-federais',
    'Declaração pré-preenchida':
        'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/preenchimento/declaracao-pre-preenchida',
    'Compensação de perdas':
        'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/compensacoes',
  };

  static String formatDateBr(String day) => day.split('-').reversed.join('/');

  static String formatMoney(num? value) =>
      value != null ? AppFormatters.brl(value.toDouble()) : 'A conferir';
}
