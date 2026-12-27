import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:equatable/equatable.dart';

abstract interface class ApiHealthProbe {
  HealthCheck start();
}

final class HealthCheck {
  const HealthCheck(this.result, this.cancel);

  final Future<Result<ApiHealthStatus>> result;
  final void Function() cancel;
}

/// Health response mapped 1:1 from `GET /api/health` in `openspec/contracts/openapi.yaml`.
final class ApiHealthStatus extends Equatable {
  const ApiHealthStatus({
    required this.status,
    required this.service,
    required this.version,
    required this.aiConfigured,
    required this.timestamp,
    this.authMode = 'oauth2-pkce+firebase-oidc-allowlist',
    this.scalarUrl = '/scalar',
    this.brapiTokenConfigured = false,
  });

  final String status;
  final String service;
  final String version;
  final bool aiConfigured;
  final DateTime timestamp;
  final String authMode;
  final String scalarUrl;
  final bool brapiTokenConfigured;

  bool get isOperational => status.toLowerCase() == 'ok';

  @override
  List<Object?> get props => [
    status,
    service,
    version,
    aiConfigured,
    timestamp,
    authMode,
    scalarUrl,
    brapiTokenConfigured,
  ];
}
