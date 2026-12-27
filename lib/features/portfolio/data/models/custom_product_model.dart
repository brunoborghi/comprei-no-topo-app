import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

/// Firestore + JSON DTO for `/users/{userId}/customProducts/{productId}`
/// aligned 1:1 with `openspec/contracts/firestore-contract.json`.
final class CustomProductModel {
  const CustomProductModel({
    required this.id,
    required this.ownerId,
    required this.code,
    required this.name,
    required this.category,
    required this.institution,
    required this.taxRegime,
    required this.curveType,
    required this.rateValue,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String code;
  final String name;
  final String category;
  final String institution;
  final String taxRegime;
  final String curveType;
  final double rateValue;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory CustomProductModel.fromEntity(CustomProductEntity e) {
    return CustomProductModel(
      id: e.id,
      ownerId: _clamp(e.ownerId, 128),
      code: _clamp(e.code, 24),
      name: _clamp(e.name, 120),
      category: _clamp(e.category, 48),
      institution: _clamp(e.institution, 80),
      taxRegime: _clamp(e.taxRegime, 32),
      curveType: e.curveType.contractValue,
      rateValue: e.rateValue.clamp(0.0, 500.0),
      notes: _clamp(e.notes, 280),
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
    );
  }

  factory CustomProductModel.fromFirestore(
    Map<String, dynamic> map, {
    required String documentId,
  }) {
    return CustomProductModel._fromMap(map, id: documentId);
  }

  factory CustomProductModel.fromJson(Map<String, dynamic> map) {
    return CustomProductModel._fromMap(
      map,
      id: _readString(map['id'], fallback: 'prod'),
    );
  }

  factory CustomProductModel._fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final code = _clamp(_readString(map['code'], fallback: id), 24);
    final rawRate = map['rateValue'] is num
        ? (map['rateValue'] as num).toDouble()
        : 0.0;

    return CustomProductModel(
      id: id,
      ownerId: _clamp(_readString(map['ownerId'], fallback: 'guest'), 128),
      code: code,
      name: _clamp(_readString(map['name'], fallback: code), 120),
      category: _clamp(_readString(map['category'], fallback: 'VGBL'), 48),
      institution: _clamp(
        _readString(map['institution'], fallback: 'Instituição'),
        80,
      ),
      taxRegime: _clamp(
        _readString(map['taxRegime'], fallback: 'Regressiva'),
        32,
      ),
      curveType: YieldCurveType.fromContract(map['curveType'] as String?)
          .contractValue,
      rateValue: rawRate.clamp(0.0, 500.0),
      notes: _clamp(_readString(map['notes'], fallback: ''), 280),
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore({required bool isCreate}) {
    return <String, dynamic>{
      'ownerId': _clamp(ownerId, 128),
      'code': _clamp(code, 24),
      'name': _clamp(name, 120),
      'category': _clamp(category, 48),
      'institution': _clamp(institution, 80),
      'taxRegime': _clamp(taxRegime, 32),
      'curveType': curveType,
      'rateValue': rateValue.clamp(0.0, 500.0),
      'notes': _clamp(notes, 280),
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'ownerId': ownerId,
    'code': code,
    'name': name,
    'category': category,
    'institution': institution,
    'taxRegime': taxRegime,
    'curveType': curveType,
    'rateValue': rateValue,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  CustomProductEntity toEntity() {
    return CustomProductEntity(
      id: id,
      ownerId: ownerId,
      code: code,
      name: name,
      category: category,
      institution: institution,
      taxRegime: taxRegime,
      curveType: YieldCurveType.fromContract(curveType),
      rateValue: rateValue,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static String _clamp(String value, int maxLen) {
    final t = value.trim();
    return t.length > maxLen ? t.substring(0, maxLen) : t;
  }

  static String _readString(Object? raw, {required String fallback}) {
    if (raw is String && raw.trim().isNotEmpty) return raw.trim();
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
