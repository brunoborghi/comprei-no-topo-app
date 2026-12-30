part of 'security_raiox_pane.dart';

/// A frase que abre o Raio-X de um ativo da carteira: a distância do topo da
/// posição e, quando as velas chegam, a compra em travessia mais antiga.
class _PositionLead extends StatefulWidget {
  const _PositionLead({required this.asset, required this.report});

  final PortfolioAssetEntity asset;
  final ReturnReport? report;

  @override
  State<_PositionLead> createState() => _PositionLeadState();
}

class _PositionLeadState extends State<_PositionLead> {
  late CntHighWater? _summit = _read();

  CntHighWater? _read() => WealthPoint.highWater(
    positionPoints(WealthHistory.position(widget.report, widget.asset.ticker)),
  );

  @override
  void didUpdateWidget(_PositionLead old) {
    super.didUpdateWidget(old);
    if (!identical(widget.report, old.report) ||
        widget.asset.ticker != old.asset.ticker) {
      _summit = _read();
    }
  }

  @override
  Widget build(BuildContext context) {
    final voice = CntVoice.of(context);
    final waiting =
        widget.report == null &&
        // Com a carteira já na tela, sem relatório é ativo fora dela.
        context.select<PortfolioFeed, bool>(
          (feed) => feed.state.pending && feed.state.snapshot.assets.isEmpty,
        );
    return BlocSelector<PurchaseReadingCubit, PurchaseReadingState, CntReadout>(
      selector: (state) => assetLead(
        _summit,
        crossingDays: oldestCrossingDays(
          readCrossings(
            state.reading,
            state.series?.bars ?? const [],
            holding: true,
          ),
        ),
        voice: voice,
      ),
      // O respiro é dela: sem frase, não fica vão.
      builder: (_, lead) => lead.isEmpty && !waiting
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: CntSpace.x3),
              child: lead.isEmpty ? CntLeadLine.waiting() : CntLeadLine(lead),
            ),
    );
  }
}
