import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/custom_product_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_transaction_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:injectable/injectable.dart';

abstract interface class PortfolioRemoteDataSource {
  Stream<PortfolioSnapshot> watchCloudPortfolio(String uid);

  Future<void> saveTransactionAndAssets({
    required String uid,
    required PortfolioTransactionEntity transaction,
    required List<PortfolioAssetEntity> updatedAssets,
    String? deletedAssetId,
  });

  Future<void> restoreSnapshot({
    required String uid,
    required PortfolioSnapshot previousSnapshot,
    required String transactionIdToRemove,
  });

  Future<void> upsertCustomProduct({
    required String uid,
    required CustomProductEntity product,
  });
}

/// Firestore implementation strictly honoring `openspec/contracts/firestore-contract.json`:
/// - Uses injected named `FirebaseFirestore` instance (never default).
/// - Bounded reads: assets <= 150, transactions <= 250, customProducts <= 100.
/// - Owner isolation: `where('ownerId', isEqualTo: uid)` and `ownerId` stamped on every write.
/// - Chunked `WriteBatch` <= 400 operations per batch.
@LazySingleton(as: PortfolioRemoteDataSource)
class PortfolioRemoteDataSourceImpl implements PortfolioRemoteDataSource {
  PortfolioRemoteDataSourceImpl(this._firestore);

  static const int _assetsLimit = 150;
  static const int _transactionsLimit = 250;
  static const int _customProductsLimit = 100;
  static const int _maxBatchOps = 400;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Stream<PortfolioSnapshot> watchCloudPortfolio(String uid) {
    final controller = StreamController<PortfolioSnapshot>();

    var assets = <PortfolioAssetEntity>[];
    var transactions = <PortfolioTransactionEntity>[];
    var customProducts = <CustomProductEntity>[];
    var classTargets = Map<AssetClass, double>.from(
      PortfolioSnapshot.defaultClassTargets,
    );

    var assetsReady = false;
    var txReady = false;
    var productsReady = false;

    void emitSnapshot() {
      if (!controller.isClosed && assetsReady && txReady && productsReady) {
        controller.add(
          PortfolioSnapshot(
            assets: assets,
            transactions: transactions,
            customProducts: customProducts,
            classTargets: classTargets,
          ),
        );
      }
    }

    final subUser = _userDoc(uid).snapshots().listen((doc) {
      final data = doc.data();
      if (data != null && data['classTargets'] is Map) {
        final raw = data['classTargets'] as Map;
        final parsed = Map<AssetClass, double>.from(
          PortfolioSnapshot.defaultClassTargets,
        );
        for (final entry in raw.entries) {
          if (entry.key is String && entry.value is num) {
            parsed[AssetClass.fromContract(entry.key as String)] =
                (entry.value as num).toDouble();
          }
        }
        classTargets = parsed;
        emitSnapshot();
      }
    }, onError: controller.addError);

    final subAssets = _userDoc(uid)
        .collection('assets')
        .where('ownerId', isEqualTo: uid)
        .limit(_assetsLimit + 1)
        .snapshots()
        .listen((snap) {
          if (snap.docs.length > _assetsLimit) {
            assetsReady = false;
            controller.addError(
              const FormatException(
                'Carteira além do limite de leitura direta. Use a API.',
              ),
            );
            return;
          }
          assets = snap.docs
              .map(
                (d) => PortfolioAssetModel.fromFirestore(
                  d.data(),
                  documentId: d.id,
                ).toEntity(),
              )
              .toList(growable: false);
          assetsReady = true;
          emitSnapshot();
        }, onError: controller.addError);

    final subTx = _userDoc(uid)
        .collection('transactions')
        .where('ownerId', isEqualTo: uid)
        .limit(_transactionsLimit + 1)
        .snapshots()
        .listen((snap) {
          if (snap.docs.length > _transactionsLimit) {
            txReady = false;
            controller.addError(
              const FormatException(
                'Carteira além do limite de leitura direta. Use a API.',
              ),
            );
            return;
          }
          transactions = snap.docs
              .map(
                (d) => PortfolioTransactionModel.fromFirestore(
                  d.data(),
                  documentId: d.id,
                ).toEntity(),
              )
              .toList(growable: false);
          txReady = true;
          emitSnapshot();
        }, onError: controller.addError);

    final subProducts = _userDoc(uid)
        .collection('customProducts')
        .where('ownerId', isEqualTo: uid)
        .limit(_customProductsLimit + 1)
        .snapshots()
        .listen((snap) {
          if (snap.docs.length > _customProductsLimit) {
            productsReady = false;
            controller.addError(
              const FormatException(
                'Carteira além do limite de leitura direta. Use a API.',
              ),
            );
            return;
          }
          productsReady = true;
          customProducts = snap.docs
              .map(
                (d) => CustomProductModel.fromFirestore(
                  d.data(),
                  documentId: d.id,
                ).toEntity(),
              )
              .toList(growable: false);
          emitSnapshot();
        }, onError: controller.addError);

    controller.onCancel = () async {
      await Future.wait([
        subUser.cancel(),
        subAssets.cancel(),
        subTx.cancel(),
        subProducts.cancel(),
      ]);
      await controller.close();
    };

    return controller.stream;
  }

  @override
  Future<void> saveTransactionAndAssets({
    required String uid,
    required PortfolioTransactionEntity transaction,
    required List<PortfolioAssetEntity> updatedAssets,
    String? deletedAssetId,
  }) async {
    final ops = <void Function(WriteBatch)>[];

    final txId = AppFormatters.sanitizeDocId(transaction.id);
    final txRef = _userDoc(uid).collection('transactions').doc(txId);
    final txModel = PortfolioTransactionModel.fromEntity(
      transaction.ownerId == uid
          ? transaction
          : PortfolioTransactionEntity(
              id: txId,
              ownerId: uid,
              date: transaction.date,
              group: transaction.group,
              type: transaction.type,
              ticker: transaction.ticker,
              assetClass: transaction.assetClass,
              quantity: transaction.quantity,
              unitPrice: transaction.unitPrice,
              totalBrl: transaction.totalBrl,
              feesBrl: transaction.feesBrl,
              status: transaction.status,
              notes: transaction.notes,
              customProductId: transaction.customProductId,
              yieldCurve: transaction.yieldCurve,
              createdAt: transaction.createdAt,
              updatedAt: transaction.updatedAt,
            ),
    );
    ops.add((b) => b.set(txRef, txModel.toFirestore(isCreate: true)));

    if (deletedAssetId != null && deletedAssetId.isNotEmpty) {
      final delRef = _userDoc(uid)
          .collection('assets')
          .doc(AppFormatters.sanitizeDocId(deletedAssetId));
      ops.add((b) => b.delete(delRef));
    }

    for (final asset in updatedAssets) {
      final assetId = AppFormatters.sanitizeDocId(asset.id);
      final assetRef = _userDoc(uid).collection('assets').doc(assetId);
      final model = PortfolioAssetModel.fromEntity(
        asset.copyWith(ownerId: uid),
      );
      ops.add(
        (b) => b.set(
          assetRef,
          model.toFirestore(isCreate: true),
          SetOptions(merge: true),
        ),
      );
    }

    await _commitChunked(ops);
  }

  @override
  Future<void> restoreSnapshot({
    required String uid,
    required PortfolioSnapshot previousSnapshot,
    required String transactionIdToRemove,
  }) async {
    final ops = <void Function(WriteBatch)>[];

    final txRef = _userDoc(uid)
        .collection('transactions')
        .doc(AppFormatters.sanitizeDocId(transactionIdToRemove));
    ops.add((b) => b.delete(txRef));

    for (final asset in previousSnapshot.assets) {
      final assetRef = _userDoc(uid)
          .collection('assets')
          .doc(AppFormatters.sanitizeDocId(asset.id));
      final model = PortfolioAssetModel.fromEntity(
        asset.copyWith(ownerId: uid),
      );
      ops.add(
        (b) => b.set(
          assetRef,
          model.toFirestore(isCreate: false),
          SetOptions(merge: true),
        ),
      );
    }

    await _commitChunked(ops);
  }

  @override
  Future<void> upsertCustomProduct({
    required String uid,
    required CustomProductEntity product,
  }) async {
    final docId = AppFormatters.sanitizeDocId(product.id);
    final ref = _userDoc(uid).collection('customProducts').doc(docId);
    final model = CustomProductModel.fromEntity(
      CustomProductEntity(
        id: docId,
        ownerId: uid,
        code: product.code,
        name: product.name,
        category: product.category,
        institution: product.institution,
        taxRegime: product.taxRegime,
        curveType: product.curveType,
        rateValue: product.rateValue,
        notes: product.notes,
        createdAt: product.createdAt,
        updatedAt: product.updatedAt,
      ),
    );
    await _firestore.runTransaction((tx) async {
      final existing = await tx.get(ref);
      if (existing.exists) {
        throw StateError('Código de contrato já cadastrado.');
      }
      tx.set(ref, model.toFirestore(isCreate: true));
    });
  }

  Future<void> _commitChunked(List<void Function(WriteBatch)> ops) async {
    for (var i = 0; i < ops.length; i += _maxBatchOps) {
      final end = (i + _maxBatchOps < ops.length)
          ? i + _maxBatchOps
          : ops.length;
      final batch = _firestore.batch();
      for (final op in ops.sublist(i, end)) {
        op(batch);
      }
      await batch.commit();
    }
  }
}
