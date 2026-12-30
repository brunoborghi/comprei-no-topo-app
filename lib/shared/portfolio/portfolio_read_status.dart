import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

extension PortfolioReadStatus on PortfolioView {
  bool get unavailable =>
      !readInProgress && (readFailed || status == PortfolioLoadStatus.failure);
  bool get pending =>
      !unavailable &&
      (readInProgress ||
          status == PortfolioLoadStatus.initial ||
          status == PortfolioLoadStatus.loading ||
          status == PortfolioLoadStatus.refreshing);
}

void _retry(BuildContext context) =>
    context.read<PortfolioRefresh>().retry(context.read<PortfolioFeed>().state);

/// A leitura da carteira falhou. Sem dado na tela, diz também quando a causa é a
/// falta de conexão, e dispensa o `CntOfflineNotice`.
class PortfolioReadFailure extends StatelessWidget {
  const PortfolioReadFailure({
    super.key,
    this.stale = false,
    this.staleSince,
    this.size = CntStateSize.section,
  });
  final bool stale;

  /// `page` quando a falha é tudo o que há na tela.
  final CntStateSize size;

  /// Hora do último dado, já escrita: "14:02".
  final String? staleSince;
  @override
  Widget build(BuildContext context) => CntLoadFailure(
    subject: 'a carteira',
    stale: stale,
    staleSince: staleSince,
    size: size,
    cause: ConnectionScope.offlineOf(context) ? 'Você está sem conexão.' : null,
    onRetry: () => _retry(context),
  );
}

/// O aviso da carteira que já está na tela: falta de conexão ou leitura que
/// falhou. Com as duas, um aviso só, com uma nova tentativa. Vai no lugar do
/// `CntOfflineNotice`. Sem nada a avisar, não ocupa espaço.
class PortfolioReadNotice extends StatelessWidget {
  const PortfolioReadNotice({super.key, required this.failed});

  /// A última leitura falhou, e o que se vê é a carteira de antes.
  final bool failed;

  @override
  Widget build(BuildContext context) {
    if (!failed) return CntOfflineNotice(onRetry: () => _retry(context));
    final readAt = context.select<PortfolioFeed, DateTime?>(
      (feed) => feed.state.lastReadAt,
    );
    final since = readAt == null ? null : CntOfflineNotice.stamp(readAt);
    if (!ConnectionScope.offlineOf(context)) {
      return PortfolioReadFailure(stale: true, staleSince: since);
    }
    return CntOfflineNotice(
      stillValid: since == null ? null : 'Exibindo os dados de $since.',
      onRetry: () => _retry(context),
    );
  }
}
