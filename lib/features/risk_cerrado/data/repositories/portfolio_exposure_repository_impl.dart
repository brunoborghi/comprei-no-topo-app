import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/reading_response.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/data/models/portfolio_exposure_model.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/portfolio_exposure_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PortfolioExposureRepository)
class PortfolioExposureRepositoryImpl implements PortfolioExposureRepository {
  const PortfolioExposureRepositoryImpl(this._dio);
  final Dio _dio;

  @override
  Future<Result<Reading<PortfolioExposure>>> getExposure(
    String ownerId, {
    CancellationSignal? read,
  }) async {
    final token = CancelToken();
    final detach = read?.onCancel(() => token.cancel());
    final generation = SessionAccess.generationOf(_dio);
    try {
      return Success(
        await readOrGap(() async {
          final response = await _dio.get<Map<String, dynamic>>(
            '/api/v1/portfolio/exposure',
            cancelToken: token,
            options: Options(
              extra: {
                'expectedOwnerId': ownerId,
                'sessionGeneration': ?generation,
                'skipAutomaticRetry': true,
              },
            ),
          );
          return portfolioExposureFromJson(
            response.data ?? const <String, dynamic>{},
          );
        }),
      );
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } on FormatException {
      return const Err(
        ServerFailure(
          code: 'exposure_invalid',
          message: 'Exposição da carteira indisponível.',
        ),
      );
    } finally {
      detach?.call();
    }
  }
}
