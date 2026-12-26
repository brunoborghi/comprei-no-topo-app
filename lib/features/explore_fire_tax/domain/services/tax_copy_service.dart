import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:intl/intl.dart';

/// Original descriptions following the fields in the Receita Federal manual.
/// The same data feeds the PDF and the on-device editor. Never parse labels,
/// market valuations or opaque contract ids to infer fiscal amounts.
class TaxCopyTemplate {
  const TaxCopyTemplate(
    this.name,
    this.destination,
    this.text,
    this.check, [
    this.source = financial,
  ]);

  final String name, destination, text, check, source;

  static const base = 'https://www.gov.br/receitafederal/pt-br';
  static const manual =
      '$base/assuntos/meu-imposto-de-renda/preenchimento/manual-mir';
  static const financial = '$manual/patrimonio/bens-financeiros';
  static const abroad = '$manual/situacoes-especificas';
  static const pension =
      '$base/acesso-a-informacao/perguntas-frequentes/imposto-de-renda/dirpf/declaracao/pgvl-vgbl';
  static const capital = '$manual/rendimentos/rendimentos-do-capital';
  static const sources = {
    financial: 'Bens financeiros',
    abroad: 'Patrimônio no exterior',
    pension: 'PGBL e VGBL',
    capital: 'Rendimentos do capital',
  };
  static const foreign =
      ' Aquisição de [valor e moeda], com recursos de [montantes por moeda de origem].';
  static const foreignCheck =
      'Confirme país, natureza jurídica, câmbio da aquisição e custo em reais.';
  static const catalog = <String, TaxCopyTemplate>{
    'Ações BR': TaxCopyTemplate(
      'Ações BR',
      'Patrimônio · Participações societárias',
      '[ativo]. Em [data], posição de [quantidade] ações [tipo].',
      'Separe as espécies de ações. Valide tipo e CNPJ da companhia.',
    ),
    'Units': TaxCopyTemplate(
      'Units',
      'Patrimônio · Conferir natureza do certificado',
      '[ativo]. Em [data], posição de [quantidade] units.',
      'Confira a composição do certificado e evite duplicar ações subjacentes.',
    ),
    'FIIs': TaxCopyTemplate(
      'FIIs',
      'Patrimônio · Fundos imobiliários',
      '[ativo]. Em [data], posição de [quantidade] cotas de fundo imobiliário.',
      'Confira CNPJ do fundo, administrador e amortizações.',
    ),
    'ETFs': TaxCopyTemplate(
      'ETFs no Brasil',
      'Patrimônio · Fundos',
      '[ativo]. Em [data], posição de [quantidade] cotas de fundo de índice.',
      'Confira se é ETF de renda fixa ou outra categoria e valide o CNPJ.',
    ),
    'BDRs': TaxCopyTemplate(
      'BDRs',
      'Patrimônio · Aplicações e investimentos',
      '[ativo]. Em [data], posição de [quantidade] certificados de depósito de valores mobiliários negociados no Brasil.',
      'Confira a instituição depositária. Não confunda com ações mantidas no exterior.',
    ),
    'Tesouro': TaxCopyTemplate(
      'Tesouro Direto',
      'Patrimônio · Títulos públicos',
      'Título público [ativo], com vencimento em [vencimento], custodiado por [instituição].',
      'Confira o título e os saldos do informe da instituição custodiante.',
    ),
    'Renda Fixa': TaxCopyTemplate(
      'Renda fixa',
      'Patrimônio · Aplicações e investimentos',
      'Aplicação em [ativo] na instituição [instituição].',
      'Confira emissor, contrato e regime. Use os saldos do informe por aplicação.',
    ),
    'Isento': TaxCopyTemplate(
      'Título isento',
      'Patrimônio · Títulos isentos',
      'Aplicação em [ativo], emitido por [emissor], com vencimento em [vencimento].',
      'Use apenas quando a isenção estiver identificada no informe.',
    ),
    'Stocks EUA': TaxCopyTemplate(
      'Ações no exterior',
      'Patrimônio · Participações no exterior',
      '[ativo]. Em [data], posição de [quantidade] ações [tipo] em [país].$foreign',
      foreignCheck,
      abroad,
    ),
    'REITs': TaxCopyTemplate(
      'REITs',
      'Patrimônio · Investimentos no exterior',
      '[ativo]. Em [data], posição de [quantidade] títulos de REIT em [país].$foreign',
      foreignCheck,
      abroad,
    ),
    'ETFs Internacionais': TaxCopyTemplate(
      'ETFs internacionais',
      'Patrimônio · Fundos no exterior',
      '[ativo]. Em [data], posição de [quantidade] cotas de ETF em [país].$foreign',
      foreignCheck,
      abroad,
    ),
    'Cripto': TaxCopyTemplate(
      'Criptoativos',
      'Patrimônio · Criptoativos',
      '[ativo]. Em [data], posição de [quantidade] unidades, com custódia em [instituição ou modelo de carteira].',
      'Separe por espécie e verifique a localização. Nunca inclua chaves privadas.',
    ),
    'Previdência / Outros': TaxCopyTemplate(
      'Previdência e outros',
      'Identificar produto no informe',
      '[ativo], contratado com [instituição]. Modalidade [produto].',
      'Escolha o modelo de PGBL ou VGBL somente após confirmar o plano.',
    ),
    'PGBL': TaxCopyTemplate(
      'PGBL',
      'Pagamentos · Previdência complementar',
      'Contribuições ao PGBL [ativo] da entidade [instituição], no ano de [ano].',
      'Use o valor das contribuições do ano. Não declare o saldo como patrimônio.',
      pension,
    ),
    'VGBL': TaxCopyTemplate(
      'VGBL',
      'Patrimônio · Outros bens e direitos',
      'Seguro VGBL [ativo] da seguradora [instituição], apólice [número da apólice].',
      'Confira os dados da apólice e os valores indicados pela seguradora.',
      pension,
    ),
    'Direitos': TaxCopyTemplate(
      'Direitos de subscrição',
      'Patrimônio · Verificar direitos em aberto',
      'Direito de subscrição [ativo]. Em [data], posição de [quantidade] direitos, com vencimento em [vencimento].',
      'Verifique a existência do direito no encerramento e a natureza no informe.',
    ),
    'Créditos': TaxCopyTemplate(
      'Créditos a receber',
      'Patrimônio · Créditos',
      'Crédito de [natureza] de [emissor], referente a [ativo], com pagamento previsto em [data de pagamento].',
      'Confirme prazo, condições e valor a receber no informe.',
    ),
    'Proventos': TaxCopyTemplate(
      'Rendimentos',
      'Rendimentos do capital',
      '[natureza] de [ativo], pagos ou creditados por [fonte pagadora] em [ano].',
      'Separe dividendos, JCP e outros rendimentos por fonte e regime.',
      capital,
    ),
  };
}

class TaxCopyEntry {
  const TaxCopyEntry(
    this.label,
    this.template,
    this.text,
    this.fields,
    this.note,
  );

  final String label, text, note;
  final TaxCopyTemplate template;
  final Map<String, String> fields;

  bool get needsInput => text.contains('[');

  static List<TaxCopyEntry> models() => const TaxCopyService().buildModels();

  static List<TaxCopyEntry> portfolio(TaxReportEntity report) =>
      const TaxCopyService().buildPortfolioEntries(report);
}

/// Pure-Dart service generating Receita Federal "Copia e Cola" declaration entries.
class TaxCopyService {
  const TaxCopyService();

  List<TaxCopyEntry> buildModels() => [
    for (final t in TaxCopyTemplate.catalog.values)
      TaxCopyEntry(
        t.name,
        t,
        t.text,
        const {},
        'Modelo · substitua os campos entre colchetes.',
      ),
  ];

  List<TaxCopyEntry> buildPortfolioEntries(TaxReportEntity report) {
    String clean(String? v) =>
        v == null ? '' : v.trim().replaceAll(RegExp(r'\s+'), ' ');

    final year = report.year;
    final cut = (report.asOf ?? '$year-12-31').split('-').reversed.join('/');
    final money = NumberFormat('0.00', 'pt_BR');
    final units = NumberFormat('0.################', 'pt_BR');
    final docs = report.sections.any((s) => s.title == 'Saldos');
    final rows =
        report.sections
            .where((s) => s.title == (docs ? 'Saldos' : 'Bens e Direitos'))
            .firstOrNull
            ?.rows ??
        const <TaxSectionRowEntity>[];

    final lots = <(String, String), TaxHoldingEntity>{
      for (final h in report.assessment?.holdings ?? const <TaxHoldingEntity>[])
        (clean(h.product), clean(h.ticker)): h,
    };

    final result = <TaxCopyEntry>[];

    void add({
      required String product,
      required String ticker,
      required TaxRowOriginEntity origin,
      required TaxRowPropertyEntity details,
      required num? quantity,
      required num? opening,
      required num? closing,
      required bool hasValues,
      required bool verified,
    }) {
      final name = clean(details.name);
      final asset = [
        if (ticker.isNotEmpty) ticker,
        if (name.isNotEmpty && name != ticker) name,
      ].join(' · ');
      final institution = clean(origin.institution);
      final issuer = verified ? clean(details.issuer) : '';
      final known = verified || (!docs && hasValues);
      final code = ticker.toUpperCase();
      var key = product;
      if (product == 'Ações BR' && RegExp(r'^[A-Z0-9]{4}11$').hasMatch(code)) {
        key = 'Units';
      }
      if (product == 'ETFs' && details.currency == 'USD') {
        key = 'ETFs Internacionais';
      }
      if (product == 'Previdência / Outros') {
        for (final p in ['PGBL', 'VGBL']) {
          if (RegExp('(^|[^A-Z])$p([^A-Z]|\$)').hasMatch(asset.toUpperCase())) {
            key = p;
          }
        }
      }
      final t =
          TaxCopyTemplate.catalog[key] ??
          const TaxCopyTemplate(
            'Outros',
            'Conferir natureza no informe',
            '[ativo]. [Descrição conforme o informe].',
            'Confira a natureza do produto.',
          );
      // B3, https://borainvestir.b3.com.br/glossario/codigos-das-acoes/
      final type =
          key == 'Ações BR' && RegExp(r'^[A-Z0-9]{4}[3-8]$').hasMatch(code)
          ? const {
              '3': 'ordinárias',
              '4': 'preferenciais',
              '5': 'preferenciais classe A',
              '6': 'preferenciais classe B',
              '7': 'preferenciais classe C',
              '8': 'preferenciais classe D',
            }[code[4]]!
          : '';
      final replacements = {
        'ativo': asset,
        'ano': '$year',
        'data': cut,
        'instituição': institution,
        'quantidade': quantity != null ? units.format(quantity) : '',
        'tipo': type,
      };
      var description = t.text.replaceAllMapped(RegExp(r'\[([^\]]+)\]'), (m) {
        final v = replacements[m[1]];
        return v == null || v.isEmpty ? m[0]! : v;
      });
      if (quantity == 1) {
        const names = {
          '1 ações ordinárias': '1 ação ordinária',
          '1 ações preferenciais': '1 ação preferencial',
          '1 ações [tipo]': '1 ação [tipo]',
          '1 cotas': '1 cota',
          '1 units': '1 unit',
          '1 certificados': '1 certificado',
          '1 títulos': '1 título',
          '1 unidades': '1 unidade',
          '1 direitos': '1 direito',
        };
        for (final change in names.entries) {
          description = description.replaceFirst(change.key, change.value);
        }
      }
      if (asset.isNotEmpty &&
          quantity == 0 &&
          closing == 0 &&
          key != 'PGBL') {
        description = '$asset. Sem posição em $cut.';
      }
      final statement = clean(origin.statement);
      final label = [
        if (asset.isNotEmpty) asset else t.name,
        if (institution.isNotEmpty) institution,
        if (statement.isNotEmpty) 'Informe $statement',
      ].join(' · ');

      result.add(
        TaxCopyEntry(
          label,
          t,
          description,
          {
            if (ticker.isNotEmpty) 'Ativo': ticker,
            if (issuer.isNotEmpty)
              (RegExp(r'^\d{14}$').hasMatch(issuer) &&
                          ![
                            'Stocks EUA',
                            'REITs',
                            'ETFs Internacionais',
                            'Cripto',
                          ].contains(key)
                      ? 'CNPJ do emissor'
                      : 'Identificação do emissor'):
                  issuer,
            if (institution.isNotEmpty) 'Instituição': institution,
            if (key != 'PGBL') ...{
              if (quantity != null) 'Quantidade': units.format(quantity),
              if (opening != null) '31/12/${year - 1}': money.format(opening),
              if (closing != null) cut: money.format(closing),
            },
          },
          verified
              ? 'Informe conciliado'
              : known
              ? 'Cálculo da carteira'
              : 'Complete com o informe',
        ),
      );
    }

    for (final r in rows) {
      final origin = r.origin;
      final product = clean(origin.product);
      if (product.isEmpty) continue;
      final ticker = clean(origin.ticker);
      final meta = r.property;
      final verified = docs && r.status == 'matched' && meta.isNotEmpty;
      final lot = lots.remove((product, ticker));

      final num? quantity;
      final num? opening;
      final num? closing;
      final bool hasValues;
      if (docs) {
        if (verified) {
          quantity = meta.units;
          opening = meta.opening;
          closing = meta.closing;
          hasValues = meta.isNotEmpty;
        } else {
          quantity = null;
          opening = null;
          closing = null;
          hasValues = false;
        }
      } else if (meta.currency == 'USD') {
        quantity = null;
        opening = null;
        closing = null;
        hasValues = false;
      } else if (lot != null) {
        quantity = lot.units;
        opening = lot.opening;
        closing = lot.closing;
        hasValues = true;
      } else {
        quantity = null;
        opening = null;
        closing = null;
        hasValues = false;
      }

      add(
        product: product,
        ticker: ticker,
        origin: origin,
        details: meta,
        quantity: quantity,
        opening: opening,
        closing: closing,
        hasValues: hasValues,
        verified: verified,
      );
    }

    if (!docs) {
      for (final e in lots.entries) {
        final holding = e.value;
        add(
          product: e.key.$1,
          ticker: e.key.$2,
          origin: const TaxRowOriginEntity(),
          details: TaxRowPropertyEntity(
            name: holding.name,
            currency: holding.currency,
          ),
          quantity: holding.units,
          opening: holding.opening,
          closing: holding.closing,
          hasValues: true,
          verified: false,
        );
      }
    }

    result.sort((a, b) => a.label.compareTo(b.label));
    return result;
  }
}
