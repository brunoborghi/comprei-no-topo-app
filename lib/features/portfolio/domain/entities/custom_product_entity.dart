import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';

/// Domain representation of `/users/{userId}/customProducts/{productId}` from
/// `openspec/contracts/firestore-contract.json`.
final class CustomProductEntity extends Equatable {
  const CustomProductEntity({
    required this.id,
    required this.ownerId,
    required this.code,
    required this.name,
    required this.category,
    required this.institution,
    required this.curveType,
    required this.rateValue,
    required this.createdAt,
    required this.updatedAt,
    this.taxRegime = 'Regressiva',
    this.notes = '',
  });

  final String id;
  final String ownerId;
  final String code;
  final String name;
  final String category;
  final String institution;
  final String taxRegime;
  final YieldCurveType curveType;
  final double rateValue;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        id,
        ownerId,
        code,
        name,
        category,
        institution,
        taxRegime,
        curveType,
        rateValue,
        notes,
        createdAt,
        updatedAt,
      ];
}
