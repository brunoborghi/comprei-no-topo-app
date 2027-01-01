import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/earnings_note_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/thesis_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/earnings_note_block.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/thesis_block.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// A tese e o último balanço, na largura do painel do Raio-X.
const raioXTeseScreens = <ScreenStory>[
  ScreenStory('Raio-X: tese', [
    ScreenState('De pé', _standing),
    ScreenState('Em dúvida', _doubtful),
    ScreenState('Quebrada', _broken),
    ScreenState('Sem dado para conferir', _noData),
    ScreenState('Sem tese', _blank),
    ScreenState('Conferindo', _checking),
    ScreenState('Falha ao gravar', _saveFailed),
    ScreenState('Mudou em outro aparelho', _conflict),
    ScreenState('Limite de teses', _tooMany),
    ScreenState('Falha ao apagar', _deleteFailed),
    ScreenState('Falha da conferência', _checkFailed),
    ScreenState('IA desligada', _off),
    ScreenState('Teto do dia', _limit),
    ScreenState('Carregando', _loading),
    ScreenState('Falha', _failure),
    ScreenState('Valores ocultos', _standing, masked: true),
  ]),
  ScreenStory('Raio-X: último balanço', [
    ScreenState('Pronto', _note),
    ScreenState('Ainda não pedido', _noteIdle),
    ScreenState('Carregando', _noteLoading),
    ScreenState('Falha da IA', _noteFailed),
    ScreenState('IA desligada', _noteOff),
    ScreenState('Teto do dia', _noteLimit),
    ScreenState('Valores ocultos', _note, masked: true),
  ]),
];

const _sentence = 'Paga proventos todo ano e a dívida está caindo.';

Thesis _thesis(ThesisStatus? status, [String? reason]) => Thesis(
  ticker: 'CNTA3',
  text: _sentence,
  version: 3,
  updatedAt: DateTime(2026, 10, 2),
  check: status == null
      ? null
      : ThesisCheck(
          status: status,
          checkedAt: DateTime(2026, 12, 20),
          reason: reason,
          referencePeriod: status == ThesisStatus.noData ? null : '3T26',
        ),
);

Widget _block(ThesisView view, {String? draft, String id = ''}) =>
    RaioXBlockStage(
      child: ThesisBlock(
        view,
        key: ValueKey((id, view, draft)),
        draft: draft,
        onSave: (_) {},
        onDelete: () {},
        onCheck: () {},
        onRetry: () {},
      ),
    );

final _ok = _thesis(
  ThesisStatus.standing,
  'A empresa pagou proventos nos quatro trimestres, e a dívida líquida caiu de '
  '1,9 para 1,4 vez o EBITDA.',
);

Widget _standing(BuildContext _) => _block(ThesisViewReady(thesis: _ok));
Widget _doubtful(BuildContext _) => _block(
  ThesisViewReady(
    thesis: _thesis(
      ThesisStatus.doubtful,
      'Os proventos continuam, mas a dívida líquida parou de cair no último '
      'trimestre.',
    ),
  ),
);
Widget _broken(BuildContext _) => _block(
  ThesisViewReady(
    thesis: _thesis(
      ThesisStatus.broken,
      'A dívida líquida subiu de 1,4 para 2,6 vezes o EBITDA em 12 meses. A '
      'frase dizia que ela estava caindo.',
    ),
  ),
);
Widget _noData(BuildContext _) =>
    _block(ThesisViewReady(thesis: _thesis(ThesisStatus.noData)));
Widget _blank(BuildContext _) => _block(const ThesisViewReady());
Widget _checking(BuildContext _) => _block(
  ThesisViewReady(
    thesis: _thesis(null),
    ai: const InsightAi(status: InsightAiStatus.loading),
  ),
);
Widget _saveFailed(BuildContext _) =>
    _block(const ThesisViewReady(save: ThesisSave.failed), draft: _sentence);
Widget _conflict(BuildContext _) => _block(
  ThesisViewReady(thesis: _ok, save: ThesisSave.conflict),
  draft: 'Paga proventos e cresce sem emitir ações.',
);
Widget _tooMany(BuildContext _) =>
    _block(const ThesisViewReady(save: ThesisSave.tooMany), draft: _sentence);
Widget _deleteFailed(BuildContext _) =>
    _block(ThesisViewReady(thesis: _ok, save: ThesisSave.deleteFailed));
Widget _checkFailed(BuildContext _) => _block(
  ThesisViewReady(
    thesis: _ok,
    ai: const InsightAi(status: InsightAiStatus.failed),
  ),
);
Widget _off(BuildContext _) => _block(
  ThesisViewReady(
    thesis: _ok,
    ai: const InsightAi(status: InsightAiStatus.off),
  ),
);
Widget _limit(BuildContext _) => _block(
  ThesisViewReady(
    thesis: _ok,
    ai: const InsightAi(status: InsightAiStatus.dailyLimit),
  ),
);
Widget _loading(BuildContext _) => _block(const ThesisViewLoading());
Widget _failure(BuildContext _) => _block(const ThesisViewFailure());

Widget _earnings(EarningsNoteView view) =>
    RaioXBlockStage(child: EarningsNoteBlock(view, onAsk: () {}));

Widget _note(BuildContext _) => _earnings(_noteView);

final _noteView = EarningsNoteView(
  weightPct: 8,
  ai: const InsightAi(remaining: 9),
  note: EarningsNote(
    ticker: 'CNTA3',
    quarter: '3T26',
    generatedAt: DateTime(2026, 12, 29),
    headline: 'Lucro maior com receita quase parada',
    changes: const [
      'O lucro líquido subiu 12% em um ano.',
      'A receita cresceu 2%, menos que a inflação do período.',
      'A dívida líquida caiu de 1,9 para 1,4 vez o EBITDA.',
    ],
    attention: 'A margem subiu por corte de despesas, e não por vender mais.',
  ),
);
Widget _noteIdle(BuildContext _) => _earnings(const EarningsNoteView());
Widget _noteLoading(BuildContext _) => _earnings(
  const EarningsNoteView(ai: InsightAi(status: InsightAiStatus.loading)),
);
Widget _noteFailed(BuildContext _) => _earnings(
  const EarningsNoteView(ai: InsightAi(status: InsightAiStatus.failed)),
);
Widget _noteOff(BuildContext _) => _earnings(
  const EarningsNoteView(ai: InsightAi(status: InsightAiStatus.off)),
);
Widget _noteLimit(BuildContext _) => _earnings(
  const EarningsNoteView(ai: InsightAi(status: InsightAiStatus.dailyLimit)),
);

/// Os dois blocos dentro do Raio-X inteiro. Só ação e fundo têm o que conferir.
const raioXInsights = AssetInsightBuilders(
  thesis: _paneThesis,
  earningsNote: _paneNote,
  purchasePreview: _noPurchase,
);

Widget? _paneThesis(BuildContext _, {required PortfolioAssetEntity asset}) {
  final covered =
      asset.assetClass == AssetClass.acoesBr ||
      asset.assetClass == AssetClass.fiis;
  return ThesisBlock(
    ThesisViewReady(
      thesis: covered
          ? _ok
          : Thesis(
              ticker: asset.ticker,
              text: 'Rende acima do CDI e vence antes de eu precisar.',
              version: 1,
              updatedAt: DateTime(2026, 10, 2),
              check: ThesisCheck(
                status: ThesisStatus.noData,
                checkedAt: DateTime(2026, 12, 20),
              ),
            ),
    ),
    onSave: (_) {},
    onDelete: () {},
    onCheck: () {},
    onRetry: () {},
  );
}

Widget? _paneNote(BuildContext _, {required PortfolioAssetEntity asset}) =>
    EarningsNoteBlock(
      EarningsNoteView(note: _noteView.note, weightPct: asset.weightPct),
      onAsk: () {},
    );

Widget? _noPurchase(
  BuildContext _, {
  required String ticker,
  required AssetClass assetClass,
  required double quantity,
  required double priceBrl,
  required double price,
  required CurrencyCode currency,
}) => null;

/// Um bloco na largura do painel lateral, encostado na margem direita. No
/// celular, a tela inteira.
class RaioXBlockStage extends StatelessWidget {
  const RaioXBlockStage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ColoredBox(
      color: context.cnt.canvas,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(CntPageScaffold.marginFor(width)),
        child: Align(
          alignment: Alignment.topRight,
          child: SizedBox(
            width: width < CntBreakpoint.tablet.min
                ? double.infinity
                : AppLayoutTokens.drawerWidth(
                    width,
                    minimum: CntPanelSize.lg.width,
                  ),
            child: child,
          ),
        ),
      ),
    );
  }
}
