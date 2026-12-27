import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';

final class LoadSecurityProfile {
  const LoadSecurityProfile(this._repository);
  final MarketQuotesRepository _repository;

  static String _symbol(String ticker) =>
      ticker.trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');

  Future<Result<DynamicAssetProfileEntity>> call(String ticker) async {
    if (_symbol(ticker).isEmpty) {
      return const Err(ValidationFailure(message: 'Ativo não informado.'));
    }
    try {
      final result = await _repository.fetchAssetProfile(ticker);
      final profile = result.dataOrNull;
      if (profile != null && _symbol(profile.ticker) != _symbol(ticker)) {
        return const Err(
          ServerFailure(message: 'O perfil recebido pertence a outro ativo.'),
        );
      }
      return result;
    } on Exception {
      return const Err(NetworkFailure());
    }
  }
}
