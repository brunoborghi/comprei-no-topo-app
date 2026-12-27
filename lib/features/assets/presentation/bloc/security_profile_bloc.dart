import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/compute_valuation_usecase.dart';
import '../../domain/usecases/load_security_profile.dart';

sealed class SecurityProfileEvent {
  const SecurityProfileEvent();
}

final class ProfileRequested extends SecurityProfileEvent {
  const ProfileRequested(this.asset);
  final PortfolioAssetEntity asset;
}

final class PositionUpdated extends SecurityProfileEvent {
  const PositionUpdated(this.asset);
  final PortfolioAssetEntity asset;
}

final class DesiredYieldChanged extends SecurityProfileEvent {
  const DesiredYieldChanged(this.percent);
  final int percent;
}

typedef SecurityProfileState = ({
  PortfolioAssetEntity asset,
  int desiredDyPct,
  DynamicAssetProfileEntity? profile,
  bool loading,
  Failure? failure,
  SecurityAssessment assessment,
});

/// A pending profile may finish after a quote, a new target or a ticker change.
final class SecurityProfileBloc
    extends Bloc<SecurityProfileEvent, SecurityProfileState> {
  SecurityProfileBloc(PortfolioAssetEntity asset, this._compute, this._load)
    : super((
        asset: asset,
        desiredDyPct: 6,
        profile: null,
        loading: _load != null,
        failure: null,
        assessment: _compute.assess(asset, null, 6),
      )) {
    on<ProfileRequested>(_request, transformer: restartable());
    on<PositionUpdated>((event, emit) {
      if (event.asset.ticker == state.asset.ticker) {
        emit(
          _resolve(
            event.asset,
            state.profile,
            state.desiredDyPct,
            loading: state.loading,
            failure: state.failure,
          ),
        );
      }
    });
    on<DesiredYieldChanged>((event, emit) {
      emit(
        _resolve(
          state.asset,
          state.profile,
          event.percent,
          loading: state.loading,
          failure: state.failure,
        ),
      );
    });
    if (_load != null) add(ProfileRequested(asset));
  }
  final ComputeValuationUseCase _compute;
  final LoadSecurityProfile? _load;

  SecurityProfileState _resolve(
    PortfolioAssetEntity asset,
    DynamicAssetProfileEntity? profile,
    int target, {
    bool loading = false,
    Failure? failure,
  }) => (
    asset: asset,
    desiredDyPct: target,
    profile: profile,
    loading: loading,
    failure: failure,
    assessment: _compute.assess(asset, profile, target),
  );

  Future<void> _request(
    ProfileRequested event,
    Emitter<SecurityProfileState> emit,
  ) async {
    final load = _load;
    emit(
      _resolve(event.asset, null, state.desiredDyPct, loading: load != null),
    );
    if (load == null) return;
    final result = await load(event.asset.ticker);
    if (emit.isDone || state.asset.ticker != event.asset.ticker) return;
    emit(
      _resolve(
        state.asset,
        result.dataOrNull,
        state.desiredDyPct,
        failure: result.failureOrNull,
      ),
    );
  }
}
