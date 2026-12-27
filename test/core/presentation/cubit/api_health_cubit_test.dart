import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/api_health.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _Probe implements ApiHealthProbe {
  final requests = <Completer<Result<ApiHealthStatus>>>[];
  final cancelled = <int>[];

  @override
  HealthCheck start() {
    final id = requests.length;
    final request = Completer<Result<ApiHealthStatus>>();
    requests.add(request);
    return HealthCheck(request.future, () => cancelled.add(id));
  }
}

void main() {
  final online = Success(
    ApiHealthStatus(
      status: 'ok',
      service: 'api',
      version: '1',
      aiConfigured: false,
      timestamp: DateTime.utc(2026),
    ),
  );
  const offline = Err<ApiHealthStatus>(ServerFailure(message: 'offline'));

  test('a cancelled response cannot overwrite a more recent success', () async {
    final probe = _Probe();
    final cubit = ApiHealthCubit(probe);
    final first = cubit.checkHealth();
    expect(cubit.state.status, HealthLoadStatus.loading);
    final second = cubit.checkHealth();
    expect(probe.cancelled, [0]);
    probe.requests[1].complete(online);
    await second;
    expect(cubit.state.status, HealthLoadStatus.online);
    final latest = cubit.state;
    probe.requests.first.complete(offline);
    await first;
    expect(cubit.state, same(latest));
    await cubit.close();
    expect(probe.cancelled, [0]);
  });

  test(
    'failure, retry and close ignore late replies and further calls',
    () async {
      final probe = _Probe();
      final cubit = ApiHealthCubit(probe);
      final first = cubit.checkHealth();
      probe.requests.first.complete(offline);
      await first;
      expect(cubit.state.status, HealthLoadStatus.offline);
      expect(cubit.state.errorMessage, 'offline');
      final retry = cubit.checkHealth();
      expect(cubit.state.errorMessage, isNull);
      await cubit.close();
      expect(probe.cancelled, [1]);
      probe.requests.last.complete(online);
      await retry;
      await cubit.checkHealth();
      expect(probe.requests, hasLength(2));
      expect(cubit.state.health, isNull);
    },
  );
}
