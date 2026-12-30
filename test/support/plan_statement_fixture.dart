import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';

/// Chaves no formato que o app gera.
const planKey = '0123456789abcdef0123456789abcdef';
const planRevertKey = 'fedcba9876543210fedcba9876543210';

/// Um PDF que só tem a assinatura. Nenhum extrato real entra nos testes.
final planPdf = Uint8List.fromList('%PDF-1.4 ficticio'.codeUnits);

/// Resposta sintética da prévia, com um mês gravado e um novo.
Map<String, dynamic> planPreviewJson({
  bool writable = true,
  List<Map<String, dynamic>> issues = const [],
  Map<String, dynamic>? swap,
}) => {
  'source': 'ifm',
  'planId': '0000',
  'planCnpj': null,
  'through': '2026-11',
  'ticker': 'PLANO-A',
  'units': 200.5,
  'balanceBrl': 240.6,
  'writable': writable,
  'months': <Map<String, dynamic>>[
    <String, dynamic>{
      'month': '2026-10',
      'profile': 'Perfil A',
      'ticker': 'PLANO-A',
      'quote': 1.1,
      'balanceBrl': 110,
      'units': 100,
      'status': 'ok',
    },
    <String, dynamic>{
      'month': '2026-11',
      'profile': 'Perfil B',
      'ticker': 'PLANO-A',
      'quote': 1.2,
      'balanceBrl': 240.6,
      'units': 200.5,
      'status': 'ok',
    },
  ],
  'rows': <Map<String, dynamic>>[
    <String, dynamic>{
      'transaction': _aporte('2026-10-31', 110),
      'status': 'existing',
    },
    <String, dynamic>{
      'transaction': _aporte('2026-11-30', 120.6),
      'status': 'new',
    },
  ],
  'quotes': [
    {'ticker': 'PLANO-A', 'day': '2026-10-31', 'quote': 1.1},
    {'ticker': 'PLANO-A', 'day': '2026-11-30', 'quote': 1.2},
  ],
  'issues': issues,
  'swap': swap,
};

Map<String, dynamic> _aporte(String date, double total) => {
  'date': date,
  'type': 'Aporte',
  'ticker': 'PLANO-A',
  'assetClass': 'Previdência & Outros',
  'quantity': total / 1.2,
  'unitPrice': 1.2,
  'totalBrl': total,
  'notes': '',
};

final Map<String, dynamic> planSwapJson = {
  'removed': ['a', 'b', 'c'],
  'pending': [
    {'date': '2026-12-15', 'type': 'Aporte', 'totalBrl': 50},
  ],
  'removedBrl': 230.6,
  'contributedBrl': 230.6,
};

Map<String, dynamic> planIssueJson(String code, [String month = '']) => {
  'month': month,
  'code': code,
  'detail': 'Detalhe da API',
};

PlanImportAttempt planAttempt({
  String id = planKey,
  int revision = 17,
  PlanStatementMode mode = PlanStatementMode.append,
  String? migratedTicker,
}) => PlanImportAttempt(
  operationId: id,
  ownerId: 'fixture',
  revision: revision,
  file: PlanStatementFile('historico.pdf', planPdf),
  mode: mode,
  migratedTicker: migratedTicker,
);
