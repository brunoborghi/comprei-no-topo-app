import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class SecurityRaioXState extends Equatable {
  const SecurityRaioXState({
    this.ticker = '',
    this.pending = false,
    this.failed = false,
    this.desiredDyPct = 6,
    this.marketProfile,
    this.resolvedPrice,
    this.resolvedDy,
    this.resolvedLpa,
    this.resolvedVpa,
    this.resolvedAvgDps5y,
    this.valuation,
  });

  final String ticker;
  final bool pending;
  final bool failed;
  final int desiredDyPct;
  final DynamicAssetProfileEntity? marketProfile;
  final double? resolvedPrice;
  final double? resolvedDy;
  final double? resolvedLpa;
  final double? resolvedVpa;
  final double? resolvedAvgDps5y;
  final SecurityValuationResult? valuation;

  SecurityRaioXState copyWith({
    String? ticker,
    bool? pending,
    bool? failed,
    int? desiredDyPct,
    DynamicAssetProfileEntity? marketProfile,
    bool clearProfile = false,
    double? resolvedPrice,
    bool clearPrice = false,
    double? resolvedDy,
    bool clearDy = false,
    double? resolvedLpa,
    bool clearLpa = false,
    double? resolvedVpa,
    bool clearVpa = false,
    double? resolvedAvgDps5y,
    bool clearAvgDps5y = false,
    SecurityValuationResult? valuation,
    bool clearValuation = false,
  }) {
    return SecurityRaioXState(
      ticker: ticker ?? this.ticker,
      pending: pending ?? this.pending,
      failed: failed ?? this.failed,
      desiredDyPct: desiredDyPct ?? this.desiredDyPct,
      marketProfile: clearProfile ? null : (marketProfile ?? this.marketProfile),
      resolvedPrice: clearPrice ? null : (resolvedPrice ?? this.resolvedPrice),
      resolvedDy: clearDy ? null : (resolvedDy ?? this.resolvedDy),
      resolvedLpa: clearLpa ? null : (resolvedLpa ?? this.resolvedLpa),
      resolvedVpa: clearVpa ? null : (resolvedVpa ?? this.resolvedVpa),
      resolvedAvgDps5y:
          clearAvgDps5y ? null : (resolvedAvgDps5y ?? this.resolvedAvgDps5y),
      valuation: clearValuation ? null : (valuation ?? this.valuation),
    );
  }

  @override
  List<Object?> get props => [
    ticker,
    pending,
    failed,
    desiredDyPct,
    marketProfile,
    resolvedPrice,
    resolvedDy,
    resolvedLpa,
    resolvedVpa,
    resolvedAvgDps5y,
    valuation,
  ];
}

@injectable
final class SecurityRaioXCubit extends Cubit<SecurityRaioXState> {
  SecurityRaioXCubit(this._quotesRepository, this._computeValuation)
    : super(const SecurityRaioXState());

  final MarketQuotesRepository _quotesRepository;
  final ComputeValuationUseCase _computeValuation;

  int _generation = 0;
  PortfolioAssetEntity? _currentAsset;

  Future<void> loadForAsset(PortfolioAssetEntity asset) async {
    final tickerChanged = _currentAsset?.ticker != asset.ticker;
    _currentAsset = asset;
    final profile = tickerChanged ? null : state.marketProfile;
    _recompute(
      asset: asset,
      profile: profile,
      desiredDyPct: state.desiredDyPct,
      pending: true,
      failed: false,
    );

    final generation = ++_generation;
    final result = await _quotesRepository.fetchAssetProfile(asset.ticker);
    if (isClosed || generation != _generation) return;
    final loaded = result.dataOrNull;
    _recompute(
      asset: _currentAsset ?? asset,
      profile: loaded,
      desiredDyPct: state.desiredDyPct,
      pending: false,
      failed: loaded == null,
    );
  }

  void syncAsset(PortfolioAssetEntity asset) {
    if (_currentAsset?.ticker != asset.ticker) {
      loadForAsset(asset);
      return;
    }
    _currentAsset = asset;
    _recompute(
      asset: asset,
      profile: state.marketProfile,
      desiredDyPct: state.desiredDyPct,
      pending: state.pending,
      failed: state.failed,
    );
  }

  void setDesiredDyPct(int dyPct) {
    final asset = _currentAsset;
    if (asset == null) {
      emit(state.copyWith(desiredDyPct: dyPct));
      return;
    }
    _recompute(
      asset: asset,
      profile: state.marketProfile,
      desiredDyPct: dyPct,
      pending: state.pending,
      failed: state.failed,
    );
  }

  void _recompute({
    required PortfolioAssetEntity asset,
    required DynamicAssetProfileEntity? profile,
    required int desiredDyPct,
    required bool pending,
    required bool failed,
  }) {
    final price = !asset.lacksValuation && asset.currentPrice > 0
        ? asset.currentPrice
        : (profile?.price != null && profile!.price > 0 ? profile.price : null);

    final assetDy = asset.dy12m;
    final profileDy = profile?.dy12m ?? profile?.fundamentals.dividendYieldPct;
    final dy = assetDy != null && assetDy > 0
        ? assetDy
        : (profileDy != null && profileDy > 0 ? profileDy : null);

    final rawLpa = profile?.fundamentals.lpa;
    final lpa = rawLpa != null && rawLpa > 0 ? rawLpa : null;

    final rawVpa = profile?.fundamentals.vpa;
    final vpa = rawVpa != null && rawVpa > 0 ? rawVpa : null;

    final series = profile?.annualDps5y ?? const <double>[];
    final positive = series.where((v) => v > 0).toList(growable: false);
    final avgDps5y = positive.isEmpty
        ? null
        : positive.reduce((a, b) => a + b) / positive.length;

    final displayProfile = asset.effectiveDisplayProfile;
    final valuation = displayProfile.hasValuation && price != null
        ? _computeValuation(
            currentPrice: price,
            lpa: lpa,
            vpa: vpa,
            avgDps5y: avgDps5y,
            desiredDyPct: desiredDyPct.toDouble(),
          )
        : null;

    emit(
      SecurityRaioXState(
        ticker: asset.ticker,
        pending: pending,
        failed: failed,
        desiredDyPct: desiredDyPct,
        marketProfile: profile,
        resolvedPrice: price,
        resolvedDy: dy,
        resolvedLpa: lpa,
        resolvedVpa: vpa,
        resolvedAvgDps5y: avgDps5y,
        valuation: valuation,
      ),
    );
  }
}
