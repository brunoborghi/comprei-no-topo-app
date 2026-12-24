import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:injectable/injectable.dart';

/// Persists compact market intelligence summaries to the named Firestore
/// subcollection `/users/{uid}/marketSnapshots/{snapshotId}` adhering strictly
/// to `openspec/contracts/firestore-contract.json` (`v1.2.0`, max 24 summary keys).
@lazySingleton
class MarketSnapshotsFirestoreDataSource {
  MarketSnapshotsFirestoreDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static const Set<String> allowedSnapshotIds = {
    'macro',
    'treasury',
    'investor_flow',
    'dump_manifest',
  };

  static const Set<String> allowedSources = {
    'dump',
    'dadosdemercado_api',
    'bcb_public',
    'reference',
  };

  Future<void> saveSnapshot({
    required String uid,
    required String snapshotId,
    required String source,
    required Map<String, dynamic> summary,
    required int recordCount,
  }) async {
    if (uid.trim().isEmpty || !allowedSnapshotIds.contains(snapshotId)) {
      throw ArgumentError('Invalid uid or snapshotId: $snapshotId');
    }

    final safeSource = allowedSources.contains(source) ? source : 'reference';

    // Enforce contract limit: max 24 native keys in summary map (never JSON string).
    final clampedSummary = <String, dynamic>{};
    for (final entry in summary.entries.take(24)) {
      clampedSummary[entry.key] = entry.value;
    }

    final docRef = _firestore
        .collection('users')
        .doc(uid)
        .collection('marketSnapshots')
        .doc(snapshotId);

    final existing = await docRef.get();
    final payload = <String, dynamic>{
      'ownerId': uid,
      'snapshotKey': snapshotId,
      'source': safeSource,
      'summary': clampedSummary,
      'recordCount': recordCount < 0 ? 0 : recordCount,
      'updatedAt': FieldValue.serverTimestamp(),
      if (!existing.exists || existing.data()?['createdAt'] == null)
        'createdAt': FieldValue.serverTimestamp(),
    };

    await docRef.set(payload, SetOptions(merge: true));
  }

  /// Mirrors `syncMarketSnapshotsToFirestore` in `marketIntelligenceApi.ts`.
  Future<int> syncBundle({
    required String uid,
    MacroSnapshotEntity? macro,
    TreasurySnapshotEntity? treasury,
    InvestorFlowEntity? investorFlow,
    DumpStatusSummaryEntity? dumpStatus,
  }) async {
    int synced = 0;

    if (macro != null && allowedSources.contains(macro.source)) {
      await saveSnapshot(
        uid: uid,
        snapshotId: 'macro',
        source: macro.source,
        summary: {
          'referenceDate': macro.referenceDate,
          'selicPct': macro.currentRates.selicPct,
          'cdiPct': macro.currentRates.cdiPct,
          'ipca12mPct': macro.currentRates.ipca12mPct,
          'usdBrl': macro.currentRates.usdBrl,
          'focusCount': macro.focus.length,
          'yieldCurvePoints': macro.yieldCurves.length,
          'updatedAt': macro.updatedAt,
        },
        recordCount: macro.focus.length + macro.yieldCurves.length,
      );
      synced += 1;
    }

    if (treasury != null && allowedSources.contains(treasury.source)) {
      final topBond = treasury.bonds.isNotEmpty ? treasury.bonds.first : null;
      await saveSnapshot(
        uid: uid,
        snapshotId: 'treasury',
        source: treasury.source,
        summary: {
          'bondCount': treasury.bonds.length,
          'updatedAt': treasury.updatedAt,
          'sampleTopBond': topBond?.name ?? '',
          'sampleTopRate': topBond?.annualRateLabel ?? '',
        },
        recordCount: treasury.bonds.length,
      );
      synced += 1;
    }

    if (investorFlow != null && allowedSources.contains(investorFlow.source)) {
      await saveSnapshot(
        uid: uid,
        snapshotId: 'investor_flow',
        source: investorFlow.source,
        summary: {
          'range': investorFlow.range,
          'foreignMn': investorFlow.totalsMn.foreignMn,
          'institutionalMn': investorFlow.totalsMn.institutionalMn,
          'individualMn': investorFlow.totalsMn.individualMn,
          'othersMn': investorFlow.totalsMn.othersMn,
          'pointsCount': investorFlow.series.length,
          'updatedAt': investorFlow.updatedAt,
        },
        recordCount: investorFlow.series.length,
      );
      synced += 1;
    }

    if (dumpStatus != null) {
      await saveSnapshot(
        uid: uid,
        snapshotId: 'dump_manifest',
        source: dumpStatus.loadedCount > 0 ? 'dump' : 'reference',
        summary: {
          'loadedCount': dumpStatus.loadedCount,
          'totalSupported': dumpStatus.totalSupported,
          'totalRecordsIndexed': dumpStatus.totalRecordsIndexed,
          'dadosDeMercadoConfigured': dumpStatus.dadosDeMercadoConfigured,
          'updatedAt': dumpStatus.updatedAt,
        },
        recordCount: dumpStatus.totalRecordsIndexed,
      );
      synced += 1;
    }

    return synced;
  }
}
