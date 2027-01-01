import 'dart:async';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/earnings_note_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/thesis_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/earnings_note_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/thesis_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/earnings_note_block.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/thesis_block.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// O titular da sessão. Nulo, não há conta de onde ler.
String? _owner(BuildContext context) => context.select<PortfolioFeed, String?>((
  feed,
) {
  final view = feed.state;
  return view.isAuthenticated && view.ownerId.isNotEmpty ? view.ownerId : null;
});

/// A tese de um ativo da carteira. Nula sem sessão ou sem a API, como no
/// catálogo. Não depende de onde o Raio-X a coloca.
Widget? assetThesis(BuildContext context, PortfolioAssetEntity asset) {
  final owner = _owner(context);
  if (owner == null || ScreenFactory.loadTheses() == null) return null;
  return _ThesisHost(
    // Outra conta ou outro ativo começa de novo, e a resposta atrasada se perde.
    key: ValueKey((owner, asset.ticker)),
    ownerId: owner,
    ticker: asset.ticker,
  );
}

/// O último balanço de uma ação. Nulo nos mesmos casos da tese.
Widget? assetEarningsNote(BuildContext context, PortfolioAssetEntity asset) {
  final owner = _owner(context);
  if (owner == null || ScreenFactory.loadEarningsNote() == null) return null;
  final ticker = asset.ticker.trim().toUpperCase();
  // O ativo aberto pela busca não traz a posição: quem sabe é a carteira.
  final weight = context.select<PortfolioFeed, double?>((feed) {
    for (final held in feed.state.snapshot.assets) {
      if (held.quantity > 0 && held.ticker.trim().toUpperCase() == ticker) {
        return held.weightPct;
      }
    }
    return null;
  });
  return _EarningsNoteHost(
    key: ValueKey((owner, asset.ticker)),
    ownerId: owner,
    ticker: asset.ticker,
    weightPct: weight,
  );
}

class _ThesisHost extends StatefulWidget {
  const _ThesisHost({super.key, required this.ownerId, required this.ticker});

  final String ownerId, ticker;

  @override
  State<_ThesisHost> createState() => _ThesisHostState();
}

class _ThesisHostState extends State<_ThesisHost> {
  late final _cubit = ThesisCubit(
    ownerId: widget.ownerId,
    ticker: widget.ticker,
    load: ScreenFactory.loadTheses(),
    save: ScreenFactory.saveThesis(),
    delete: ScreenFactory.deleteThesis(),
    check: ScreenFactory.checkThesis(),
    drafts: ScreenFactory.thesisDrafts(),
  );
  bool _opened = false;

  void _open() =>
      unawaited(_cubit.open(aiEnabled: context.settingsNow.aiEnabled));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ai = context.settings.aiEnabled;
    if (_opened) {
      unawaited(_cubit.allowAi(ai));
    } else {
      _opened = true;
      _open();
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ThesisCubit, ThesisState>(
    bloc: _cubit,
    builder: (context, state) => ThesisBlock(
      switch (state) {
        ThesisLoading() => const ThesisViewLoading(),
        ThesisFailure(:final retrying) => ThesisViewFailure(retrying: retrying),
        ThesisReady(:final thesis, :final ai, :final save) => ThesisViewReady(
          thesis: thesis,
          ai: ai,
          save: save,
        ),
      },
      onSave: (text) => unawaited(_cubit.save(text)),
      onDelete: () => unawaited(_cubit.delete()),
      onCheck: () => unawaited(_cubit.checkAgain()),
      onRetry: _open,
      onCancel: _cubit.dismiss,
      onType: _cubit.type,
      draft: _cubit.draft,
    ),
  );
}

class _EarningsNoteHost extends StatefulWidget {
  const _EarningsNoteHost({
    super.key,
    required this.ownerId,
    required this.ticker,
    required this.weightPct,
  });

  final String ownerId, ticker;

  /// Nulo fora da carteira.
  final double? weightPct;

  @override
  State<_EarningsNoteHost> createState() => _EarningsNoteHostState();
}

class _EarningsNoteHostState extends State<_EarningsNoteHost> {
  late final _cubit = EarningsNoteCubit(
    ownerId: widget.ownerId,
    ticker: widget.ticker,
    load: ScreenFactory.loadEarningsNote(),
  );

  void _ask() => unawaited(_cubit.ask());

  /// Sozinho, só o de ativo da carteira, e uma vez.
  void _askHeld() {
    if (widget.weightPct != null &&
        context.settingsNow.aiEnabled &&
        _cubit.state is EarningsNoteIdle) {
      _ask();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _askHeld();
  }

  @override
  void didUpdateWidget(_EarningsNoteHost old) {
    super.didUpdateWidget(old);
    if (old.weightPct == null) _askHeld();
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final off = !context.settings.aiEnabled;
    return BlocBuilder<EarningsNoteCubit, EarningsNoteState>(
      bloc: _cubit,
      builder: (context, state) {
        if (state is EarningsNoteAbsent) return const SizedBox.shrink();
        final note = state is EarningsNoteReady ? state.note : null;
        return EarningsNoteBlock(
          EarningsNoteView(
            note: note,
            weightPct: widget.weightPct,
            ai: switch (state) {
              _ when off && note == null => const InsightAi(
                status: InsightAiStatus.off,
              ),
              EarningsNotePending(:final ai) => ai,
              _ => const InsightAi(),
            },
          ),
          onAsk: _ask,
        );
      },
    );
  }
}
