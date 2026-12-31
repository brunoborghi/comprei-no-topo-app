import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:dio/dio.dart';

/// Traduz o `404` das leituras de fundamentos em estado previsto. Decide por
/// `reason`: o texto de `error` é do servidor e não aparece na tela.
Future<Reading<T>> readOrGap<T>(Future<T> Function() fetch) async {
  try {
    return ReadingReady(await fetch());
  } on DioException catch (e) {
    final response = e.response;
    if (response?.statusCode != 404) rethrow;
    final body = response?.data;
    return ReadingMissing(
      body is Map && body['reason'] == 'not_applicable'
          ? ReadingGap.notApplicable
          : ReadingGap.notAvailable,
    );
  }
}
