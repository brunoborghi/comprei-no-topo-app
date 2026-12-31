import 'dart:async';

import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_amendment.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/transaction_correction.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/services/order_amounts.dart';

part 'transaction_edit_form.dart';

/// Detalhe de uma movimentação do livro, com corrigir e excluir.
Future<void> showTransactionDetail(
  BuildContext context,
  PortfolioTransactionEntity tx,
) => showCntRightDrawer<void>(
  context: context,
  title: tx.label,
  subtitle: _subtitle(tx),
  body: _TransactionFacts(tx),
  footer: TransactionActions(transactionId: tx.id),
);

String _subtitle(PortfolioTransactionEntity tx) => [
  if ((tx.ticker ?? '').isNotEmpty) tx.ticker!,
  CntFormat.dateBr(tx.date),
].join(' · ');

String _price(double value, CurrencyCode currency) =>
    '${currency == CurrencyCode.brl ? 'R\$' : currency.code} '
    '${_trimmed(value, 12, least: 2)}';

String _units(double value) => _trimmed(value, 12);

/// Todas as casas que o número tem, para a pessoa conferir o que será gravado.
String _trimmed(double value, int decimals, {int least = 0}) {
  final parts = CntFormat.decimal(value, decimals: decimals).split(',');
  final rest = parts.length < 2
      ? ''
      : parts.last.replaceFirst(RegExp(r'0+$'), '').padRight(least, '0');
  return rest.isEmpty ? parts.first : '${parts.first},$rest';
}

class _TransactionFacts extends StatelessWidget {
  const _TransactionFacts(this.tx);
  final PortfolioTransactionEntity tx;

  @override
  Widget build(BuildContext context) => CntKeyValueList(
    children: [
      if ((tx.ticker ?? '').isNotEmpty)
        CntKeyValue(label: 'Ativo', value: Text(tx.ticker!)),
      CntKeyValue(label: 'Data', value: Text(CntFormat.dateBr(tx.date))),
      if (tx.quantity case final quantity?)
        CntKeyValue(
          label: 'Quantidade',
          value: CntMaskedValue(_units(quantity), placeholder: '•••••'),
        ),
      if (tx.unitPrice case final price?)
        CntKeyValue(
          label: 'Valor unitário',
          value: CntMaskedValue(_price(price, tx.currency)),
        ),
      if (tx.feesBrl != 0)
        CntKeyValue(
          label: 'Taxas',
          value: CntMaskedValue(CntFormat.brl(tx.feesBrl)),
        ),
      if (tx.notes.isNotEmpty)
        CntKeyValue(
          label: 'Observações',
          value: CntMaskedValue(
            tx.notes,
            placeholder: '•••••',
            maxLines: null,
            overflow: TextOverflow.clip,
          ),
        ),
      CntKeyValue(
        label: 'Valor do registro',
        kind: CntKeyValueKind.emphasis,
        value: CntMaskedValue(CntFormat.brl(tx.totalBrl)),
      ),
    ],
  );
}

/// O que a correção e a exclusão têm em comum: uma tentativa por confirmação,
/// presa à revisão conferida, e o resultado dela.
mixin _Amending<T extends StatefulWidget> on State<T> {
  String? _attemptId;
  String get transactionId;

  /// A tentativa desta tela foi confirmada.
  void onConfirmed();

  void send(PortfolioView reviewed, TransactionCorrection? correction) {
    final entries = context.read<PortfolioEntries>();
    final attempt = entries.newAttemptId();
    setState(() => _attemptId = attempt);
    entries.amend(
      TransactionAmendment(
        attemptId: attempt,
        originOwnerId: reviewed.ownerId,
        expectedRevision: reviewed.snapshot.revision,
        transactionId: transactionId,
        correction: correction,
      ),
    );
  }

  Widget amending(
    Widget Function(
      BuildContext context,
      PortfolioTransactionEntity? tx, {
      required bool busy,
      required bool blocked,
      required Widget? notice,
    })
    builder,
  ) => BlocConsumer<PortfolioFeed, PortfolioView>(
    listenWhen: (before, now) =>
        _attemptId != null &&
        now.transactionAttemptId == _attemptId &&
        (before.transactionStatus != now.transactionStatus ||
            before.transactionAttemptId != now.transactionAttemptId),
    listener: (context, state) {
      if (state.transactionStatus == PortfolioTransactionStatus.confirmed) {
        onConfirmed();
      } else if (state.transactionStatus ==
              PortfolioTransactionStatus.rejected &&
          state.readFailed) {
        // A carteira na tela ficou para trás. A leitura não reenvia nada: a
        // pessoa confere o que preencheu e confirma de novo.
        context.read<PortfolioRefresh>().retry(state);
      }
    },
    builder: (context, state) {
      final uncertain =
          state.transactionStatus == PortfolioTransactionStatus.uncertain;
      final pause = context.entryPause;
      final blocked =
          pause != null ||
          uncertain ||
          state.readFailed ||
          state.readInProgress;
      final busy =
          state.transactionStatus == PortfolioTransactionStatus.pending;
      final mine =
          _attemptId != null && state.transactionAttemptId == _attemptId;
      final error = mine ? state.transactionError : null;
      final message = error == CntFailureCopy.changed && !blocked
          ? CntFailureCopy.reviewAgain
          : error ??
                (uncertain
                    ? CntFailureCopy.uncertainAmendment
                    : state.readFailed
                    ? 'Atualize a carteira antes de mudar uma movimentação.'
                    : null);
      final tx = state.snapshot.transactions
          .where((tx) => tx.id == transactionId)
          .firstOrNull;
      return builder(
        context,
        tx,
        busy: busy,
        blocked: blocked,
        // Fora do livro não há o que pausar.
        notice: pause != null && tx != null
            ? CntNotice(type: CntNoticeType.info, message: pause)
            : message == null || busy
            ? null
            : CntNotice(
                type: CntNoticeType.error,
                message: message,
                action: blocked
                    ? CntButton.ghost(
                        label: 'Atualizar carteira',
                        size: CntControlSize.sm,
                        onPressed: state.readInProgress
                            ? null
                            : () => context.read<PortfolioRefresh>().retry(
                                context.read<PortfolioFeed>().state,
                              ),
                      )
                    : null,
              ),
      );
    },
  );
}

/// "Editar" e "Excluir" de uma movimentação do livro. Some quando a linha não
/// é do livro, como um provento calculado.
class TransactionActions extends StatefulWidget {
  const TransactionActions({super.key, required this.transactionId});
  final String transactionId;

  @override
  State<TransactionActions> createState() => _TransactionActionsState();
}

class _TransactionActionsState extends State<TransactionActions>
    with _Amending {
  @override
  String get transactionId => widget.transactionId;

  @override
  void onConfirmed() => Navigator.of(context).pop();

  Future<void> _edit(PortfolioTransactionEntity tx) async {
    final unsaved = ValueNotifier(false);
    final saved = await showCntRightDrawer<bool>(
      context: context,
      title: 'Editar movimentação',
      subtitle: _subtitle(tx),
      unsaved: unsaved,
      body: _TransactionEditForm(tx, unsaved: unsaved),
    );
    // O detalhe por baixo mostra os valores antigos.
    if (saved == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _delete(PortfolioTransactionEntity tx) async {
    final reviewed = context.read<PortfolioFeed>().state;
    final confirmed = await showCntDialog<bool>(
      context: context,
      builder: (_) => CntActionDialog(
        title: 'Excluir ${tx.label.toLowerCase()}?',
        icon: CntIcons.delete,
        destructive: true,
        action: 'Excluir',
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: CntSpace.x4,
          children: [
            _TransactionFacts(tx),
            const Text(
              'A posição e os resultados serão recalculados sem ela. Não dá para desfazer.',
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && mounted) send(reviewed, null);
  }

  @override
  Widget build(BuildContext context) => amending((
    context,
    tx, {
    required busy,
    required blocked,
    required notice,
  }) {
    if (tx == null) return notice ?? const SizedBox.shrink();
    final lock = TransactionLock.of(tx);
    final ready = lock == null && !busy && !blocked;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        if (lock != null)
          CntNotice(
            type: CntNoticeType.info,
            size: CntNoticeSize.sm,
            message: CntFailureCopy.locked(lock.contractValue),
          )
        else
          ?notice,
        CntActionBar(
          primary: CntButton.secondary(
            label: 'Editar',
            icon: CntIcons.edit,
            onPressed: ready ? () => unawaited(_edit(tx)) : null,
          ),
          secondary: CntButton(
            label: 'Excluir',
            kind: CntButtonKind.dangerGhost,
            icon: CntIcons.delete,
            loading: busy && _attemptId != null,
            loadingLabel: 'Excluindo…',
            onPressed: ready ? () => unawaited(_delete(tx)) : null,
          ),
        ),
      ],
    );
  });
}
