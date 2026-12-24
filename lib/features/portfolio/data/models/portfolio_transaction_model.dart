import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';

/// Firestore + JSON DTO for `/users/{userId}/transactions/{transactionId}`
/// aligned 1:1 with `openspec/contracts/firestore-contract.json`.
final class PortfolioTransactionModel {
  const PortfolioTransactionModel({
    required this.id,
    required this.ownerId,
    required this.date,
    required this.group,
    required this.type,
    required this.ticker,
    required this.assetClass,
    required this.quantity,
    required this.unitPrice,
    required this.totalBrl,
    required this.feesBrl,
    required this.status,
    required this.notes,
    required this.customProductId,
    required this.yieldCurve,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String date;
  final String group;
  final String type;
  final String? ticker;
  final String assetClass;
  final double? quantity;
  final double? unitPrice;
  final double totalBrl;
  final double feesBrl;
  final String status;
  final String notes;
  final String? customProductId;
  final YieldCurveConfig? yieldCurve;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory PortfolioTransactionModel.fromEntity(PortfolioTransactionEntity e) {
    return PortfolioTransactionModel(
      id: e.id,
      ownerId: _clamp(e.ownerId, 128),
      date: _clamp(e.date, 10),
      group: e.group.label,
      type: e.type.label,
      ticker: e.ticker != null ? _clamp(e.ticker!, 24) : null,
      assetClass: _clamp(e.assetClass.label, 32),
      quantity: e.quantity,
      unitPrice: e.unitPrice,
      totalBrl: e.totalBrl,
      feesBrl: e.feesBrl,
      status: _clamp(e.status, 24),
      notes: _clamp(e.notes, 280),
      customProductId: e.customProductId != null
          ? _clamp(e.customProductId!, 64)
          : null,
      yieldCurve: e.yieldCurve,
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
    );
  }

  factory PortfolioTransactionModel.fromFirestore(
    Map<String, dynamic> map, {
    required String documentId,
  }) {
    return PortfolioTransactionModel._fromMap(map, id: documentId);
  }

  factory PortfolioTransactionModel.fromJson(Map<String, dynamic> map) {
    return PortfolioTransactionModel._fromMap(
      map,
      id: _readString(map['id'], fallback: 'tx'),
    );
  }

  factory PortfolioTransactionModel._fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final txType = TransactionType.fromContract(map['type'] as String?);
    final txGroup = map['group'] is String
        ? TransactionGroup.fromContract(map['group'] as String)
        : txType.defaultGroup;

    YieldCurveConfig? parsedCurve;
    if (map['yieldCurve'] is Map) {
      final raw = map['yieldCurve'] as Map;
      if (raw['curveType'] is String && raw['rateValue'] is num) {
        parsedCurve = YieldCurveConfig(
          curveType: YieldCurveType.fromContract(raw['curveType'] as String),
          rateValue: (raw['rateValue'] as num).toDouble(),
          cdiReferencePct: raw['cdiReferencePct'] is num
              ? (raw['cdiReferencePct'] as num).toDouble()
              : 11.25,
          ipcaReferencePct: raw['ipcaReferencePct'] is num
              ? (raw['ipcaReferencePct'] as num).toDouble()
              : 4.50,
        );
      }
    }

    return PortfolioTransactionModel(
      id: id,
      ownerId: _clamp(_readString(map['ownerId'], fallback: 'guest'), 128),
      date: _clamp(_readString(map['date'], fallback: '2026-01-01'), 10),
      group: txGroup.label,
      type: txType.label,
      ticker:
          map['ticker'] is String && (map['ticker'] as String).trim().isNotEmpty
          ? _clamp(map['ticker'] as String, 24)
          : null,
      assetClass: AssetClass.fromContract(map['assetClass'] as String?).label,
      quantity: map['quantity'] is num
          ? (map['quantity'] as num).toDouble()
          : null,
      unitPrice: map['unitPrice'] is num
          ? (map['unitPrice'] as num).toDouble()
          : null,
      totalBrl: map['totalBrl'] is num
          ? (map['totalBrl'] as num).toDouble()
          : 0.0,
      feesBrl: map['feesBrl'] is num ? (map['feesBrl'] as num).toDouble() : 0.0,
      status: _clamp(_readString(map['status'], fallback: 'Confirmado'), 24),
      notes: _clamp(_readString(map['notes'], fallback: ''), 280),
      customProductId: map['customProductId'] is String
          ? _clamp(map['customProductId'] as String, 64)
          : null,
      yieldCurve: parsedCurve,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore({required bool isCreate}) {
    return <String, dynamic>{
      'ownerId': _clamp(ownerId, 128),
      'date': _clamp(date, 10),
      'group': group,
      'type': type,
      if (ticker != null && ticker!.isNotEmpty) 'ticker': _clamp(ticker!, 24),
      'assetClass': _clamp(assetClass, 32),
      'quantity': ?quantity,
      'unitPrice': ?unitPrice,
      'totalBrl': totalBrl,
      'feesBrl': feesBrl,
      'status': _clamp(status, 24),
      'notes': _clamp(notes, 280),
      if (customProductId != null && customProductId!.isNotEmpty)
        'customProductId': _clamp(customProductId!, 64),
      if (yieldCurve != null)
        'yieldCurve': PortfolioAssetModel.yieldCurveToMap(yieldCurve!),
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'ownerId': ownerId,
    'date': date,
    'group': group,
    'type': type,
    'ticker': ticker,
    'assetClass': assetClass,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'totalBrl': totalBrl,
    'feesBrl': feesBrl,
    'status': status,
    'notes': notes,
    'customProductId': customProductId,
    'yieldCurve': yieldCurve != null
        ? PortfolioAssetModel.yieldCurveToMap(yieldCurve!)
        : null,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  PortfolioTransactionEntity toEntity({
    CurrencyCode currency = CurrencyCode.brl,
    String? externalId,
    double? eventFactor,
  }) {
    return PortfolioTransactionEntity(
      currency: currency,
      externalId: externalId,
      eventFactor: eventFactor,
      id: id,
      ownerId: ownerId,
      date: date,
      group: TransactionGroup.fromContract(group),
      type: TransactionType.fromContract(type),
      ticker: ticker,
      assetClass: AssetClass.fromContract(assetClass),
      quantity: quantity,
      unitPrice: unitPrice,
      totalBrl: totalBrl,
      feesBrl: feesBrl,
      status: status,
      notes: notes,
      customProductId: customProductId,
      yieldCurve: yieldCurve,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static String _clamp(String value, int maxLen) {
    final t = value.trim();
    return t.length > maxLen ? t.substring(0, maxLen) : t;
  }

  static String _readString(Object? raw, {required String fallback}) {
    if (raw is String) return raw.trim();
    return fallback;
  }

  static DateTime _parseDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate().toUtc();
    if (raw is DateTime) return raw.toUtc();
    if (raw is String) {
      return DateTime.tryParse(raw)?.toUtc() ?? DateTime.now().toUtc();
    }
    return DateTime.now().toUtc();
  }
}
