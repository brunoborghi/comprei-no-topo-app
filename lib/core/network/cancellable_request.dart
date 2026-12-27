import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:dio/dio.dart';

/// The same token remains visible to the session interceptor.
final class CancellableRequest {
  CancellableRequest(CancellationSignal? signal) {
    _detach = signal?.onCancel(() => token.cancel());
  }
  final token = CancelToken();
  void Function()? _detach;
  void dispose() => _detach?.call();
}
