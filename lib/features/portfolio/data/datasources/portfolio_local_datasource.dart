import 'dart:async';
import 'dart:convert';

import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/custom_product_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_transaction_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:injectable/injectable.dart';
import 'package:get_it/get_it.dart' show Disposable;
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class PortfolioLocalDataSource {
  Stream<PortfolioSnapshot> watchLocalSnapshot();
  PortfolioSnapshot readSnapshot();
  Future<void> saveSnapshot(PortfolioSnapshot snapshot);
}

@LazySingleton(as: PortfolioLocalDataSource)
class PortfolioLocalDataSourceImpl
    implements PortfolioLocalDataSource, Disposable {
  PortfolioLocalDataSourceImpl(this._prefs);

  static const String _storageKey = 'comprei_no_topo_local_portfolio_v1';

  final SharedPreferences _prefs;
  final StreamController<PortfolioSnapshot> _controller =
      StreamController<PortfolioSnapshot>.broadcast();

  @override
  Stream<PortfolioSnapshot> watchLocalSnapshot() async* {
    yield readSnapshot();
    yield* _controller.stream;
  }

  @override
  PortfolioSnapshot readSnapshot() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      final seeded = _buildInitialGuestDemoSnapshot();
      // Persist seed asynchronously without blocking synchronous read.
      unawaited(saveSnapshot(seeded));
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final assets = (decoded['assets'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((m) => PortfolioAssetModel.fromJson(m).toEntity())
          .toList(growable: false);
      final transactions =
          (decoded['transactions'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map((m) => PortfolioTransactionModel.fromJson(m).toEntity())
              .toList(growable: false);
      final customProducts =
          (decoded['customProducts'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map((m) => CustomProductModel.fromJson(m).toEntity())
              .toList(growable: false);

      final rawTargets = decoded['classTargets'] as Map<String, dynamic>?;
      final targets = <AssetClass, double>{
        ...PortfolioSnapshot.defaultClassTargets,
      };
      if (rawTargets != null) {
        for (final entry in rawTargets.entries) {
          if (entry.value is num) {
            targets[AssetClass.fromContract(entry.key)] = (entry.value as num)
                .toDouble();
          }
        }
      }

      return PortfolioSnapshot(
        assets: assets,
        transactions: transactions,
        customProducts: customProducts,
        classTargets: targets,
      );
    } catch (_) {
      return _buildInitialGuestDemoSnapshot();
    }
  }

  @override
  Future<void> saveSnapshot(PortfolioSnapshot snapshot) async {
    final payload = <String, dynamic>{
      'assets': snapshot.assets
          .map((a) => PortfolioAssetModel.fromEntity(a).toJson())
          .toList(growable: false),
      'transactions': snapshot.transactions
          .map((t) => PortfolioTransactionModel.fromEntity(t).toJson())
          .toList(growable: false),
      'customProducts': snapshot.customProducts
          .map((p) => CustomProductModel.fromEntity(p).toJson())
          .toList(growable: false),
      'classTargets': {
        for (final entry in snapshot.classTargets.entries)
          entry.key.label: entry.value,
      },
    };
    await _prefs.setString(_storageKey, jsonEncode(payload));
    if (!_controller.isClosed) {
      _controller.add(snapshot);
    }
  }

  PortfolioSnapshot _buildInitialGuestDemoSnapshot() {
    final now = DateTime.now().toUtc();
    final y = now.year;
    final prevY = y - 1;

    final customProducts = <CustomProductEntity>[
      CustomProductEntity(
        id: 'prod_vgbl_ipca',
        ownerId: 'guest',
        code: 'VGBL-IPCA',
        name: 'Previdência VGBL IPCA+ 6,5%',
        category: 'VGBL',
        institution: 'BTG Pactual',
        taxRegime: 'Regressiva',
        curveType: YieldCurveType.ipcaPlus,
        rateValue: 6.5,
        notes: 'Aporte mensal longo prazo',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final assets = <PortfolioAssetEntity>[
      PortfolioAssetEntity(
        id: 'asset_ITUB4',
        ownerId: 'guest',
        ticker: 'ITUB4',
        name: 'Itaú Unibanco PN',
        assetClass: AssetClass.acoesBr,
        sector: 'Financeiro',
        currency: CurrencyCode.brl,
        quantity: 600,
        avgPrice: 31.20,
        currentPrice: 35.80,
        fxRate: 1.0,
        balanceBrl: 21480.00,
        investedBrl: 18720.00,
        priceChangePct: 1.42,
        personalReturnPct: 14.74,
        weightPct: 21.48,
        dy12m: 7.40,
        yoc12m: 8.49,
        lastQuoteLabel: 'Demo local',
        brandCode: 'ITUB',
        sparkline: const [32.1, 32.8, 33.4, 34.0, 34.9, 35.8],
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioAssetEntity(
        id: 'asset_WEGE3',
        ownerId: 'guest',
        ticker: 'WEGE3',
        name: 'WEG S.A. ON',
        assetClass: AssetClass.acoesBr,
        sector: 'Bens Industriais',
        currency: CurrencyCode.brl,
        quantity: 300,
        avgPrice: 41.50,
        currentPrice: 52.40,
        fxRate: 1.0,
        balanceBrl: 15720.00,
        investedBrl: 12450.00,
        priceChangePct: 2.15,
        personalReturnPct: 26.27,
        weightPct: 15.72,
        dy12m: 1.65,
        yoc12m: 2.08,
        lastQuoteLabel: 'Demo local',
        brandCode: 'WEGE',
        sparkline: const [44.0, 46.2, 47.5, 49.1, 51.0, 52.4],
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioAssetEntity(
        id: 'asset_HGLG11',
        ownerId: 'guest',
        ticker: 'HGLG11',
        name: 'CSHG Logística FII',
        assetClass: AssetClass.fiis,
        sector: 'Logística',
        currency: CurrencyCode.brl,
        quantity: 140,
        avgPrice: 158.00,
        currentPrice: 162.50,
        fxRate: 1.0,
        balanceBrl: 22750.00,
        investedBrl: 22120.00,
        priceChangePct: -0.35,
        personalReturnPct: 2.85,
        weightPct: 22.75,
        dy12m: 8.60,
        yoc12m: 8.85,
        lastQuoteLabel: 'Demo local',
        brandCode: 'HGLG',
        sparkline: const [159.0, 160.2, 161.5, 162.8, 163.0, 162.5],
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioAssetEntity(
        id: 'asset_NVDA',
        ownerId: 'guest',
        ticker: 'NVDA',
        name: 'NVIDIA Corporation',
        assetClass: AssetClass.stocksEua,
        sector: 'Tecnologia',
        currency: CurrencyCode.usd,
        quantity: 22,
        avgPrice: 112.00,
        currentPrice: 138.50,
        fxRate: 5.72,
        balanceBrl: 17428.84,
        investedBrl: 14094.08,
        priceChangePct: 1.88,
        personalReturnPct: 23.66,
        weightPct: 17.43,
        dy12m: 0.04,
        yoc12m: 0.05,
        lastQuoteLabel: 'Demo local',
        brandCode: 'NVDA',
        sparkline: const [118.0, 122.4, 127.0, 131.5, 135.2, 138.5],
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioAssetEntity(
        id: 'asset_SELIC2029',
        ownerId: 'guest',
        ticker: 'LFT-2029',
        name: 'Tesouro Selic 2029',
        assetClass: AssetClass.tesouro,
        sector: 'Soberano',
        currency: CurrencyCode.brl,
        quantity: 1,
        avgPrice: 11200.00,
        currentPrice: 12150.00,
        fxRate: 1.0,
        balanceBrl: 12150.00,
        investedBrl: 11200.00,
        priceChangePct: 0.04,
        personalReturnPct: 8.48,
        weightPct: 12.15,
        dy12m: 0.0,
        lastQuoteLabel: 'Curva Selic',
        brandCode: 'LFT',
        sparkline: const [11350, 11520, 11680, 11840, 12000, 12150],
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioAssetEntity(
        id: 'asset_VGBL_IPCA',
        ownerId: 'guest',
        ticker: 'VGBL-IPCA',
        name: 'Previdência VGBL IPCA+ 6,5%',
        assetClass: AssetClass.previdenciaOutros,
        sector: 'Previdência Privada',
        currency: CurrencyCode.brl,
        quantity: 1,
        avgPrice: 10000.00,
        currentPrice: 11129.25,
        fxRate: 1.0,
        balanceBrl: 11129.25,
        investedBrl: 10000.00,
        priceChangePct: 0.0,
        personalReturnPct: 11.29,
        weightPct: 11.13,
        dy12m: 0.0,
        lastQuoteLabel: 'Curva anualizada',
        brandCode: 'VGBL',
        sparkline: const [10000, 10210, 10430, 10660, 10890, 11129.25],
        customProductId: 'prod_vgbl_ipca',
        yieldCurve: const YieldCurveConfig(
          curveType: YieldCurveType.ipcaPlus,
          rateValue: 6.5,
          cdiReferencePct: PlatformDefaults.cdiFallbackPct,
          ipcaReferencePct: PlatformDefaults.ipcaFallbackPct,
        ),
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final transactions = <PortfolioTransactionEntity>[
      PortfolioTransactionEntity(
        id: 'tx_demo_1',
        ownerId: 'guest',
        date: '$y-02-15',
        group: TransactionGroup.negociacao,
        type: TransactionType.compra,
        ticker: 'ITUB4',
        assetClass: AssetClass.acoesBr,
        quantity: 600,
        unitPrice: 31.20,
        totalBrl: 18720.00,
        feesBrl: 4.50,
        status: 'Confirmado',
        notes: 'Posição inicial bancos',
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'tx_demo_2',
        ownerId: 'guest',
        date: '$y-03-10',
        group: TransactionGroup.fluxoExterno,
        type: TransactionType.aporte,
        ticker: 'VGBL-IPCA',
        assetClass: AssetClass.previdenciaOutros,
        quantity: 1,
        unitPrice: 10000.00,
        totalBrl: 10000.00,
        feesBrl: 0.0,
        status: 'Confirmado',
        notes: 'Aporte previdência IPCA+ 6,5%',
        customProductId: 'prod_vgbl_ipca',
        yieldCurve: const YieldCurveConfig(
          curveType: YieldCurveType.ipcaPlus,
          rateValue: 6.5,
          cdiReferencePct: PlatformDefaults.cdiFallbackPct,
          ipcaReferencePct: PlatformDefaults.ipcaFallbackPct,
        ),
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'tx_demo_3',
        ownerId: 'guest',
        date: '$y-05-14',
        group: TransactionGroup.renda,
        type: TransactionType.rendimento,
        ticker: 'HGLG11',
        assetClass: AssetClass.fiis,
        totalBrl: 154.00,
        feesBrl: 0.0,
        status: 'Confirmado',
        notes: 'Rendimento mensal FII',
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'tx_demo_4',
        ownerId: 'guest',
        date: '$y-06-14',
        group: TransactionGroup.renda,
        type: TransactionType.rendimento,
        ticker: 'HGLG11',
        assetClass: AssetClass.fiis,
        totalBrl: 154.00,
        feesBrl: 0.0,
        status: 'Confirmado',
        notes: 'Rendimento mensal FII',
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'tx_demo_5',
        ownerId: 'guest',
        date: '$y-08-20',
        group: TransactionGroup.renda,
        type: TransactionType.jcp,
        ticker: 'ITUB4',
        assetClass: AssetClass.acoesBr,
        totalBrl: 420.00,
        feesBrl: 0.0,
        status: 'Confirmado',
        notes: 'JCP semestral Itaú',
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'tx_demo_6',
        ownerId: 'guest',
        date: '$y-10-15',
        group: TransactionGroup.renda,
        type: TransactionType.dividendo,
        ticker: 'WEGE3',
        assetClass: AssetClass.acoesBr,
        totalBrl: 118.50,
        feesBrl: 0.0,
        status: 'Confirmado',
        notes: 'Dividendos trimestrais WEG',
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'tx_demo_7',
        ownerId: 'guest',
        date: '$y-11-14',
        group: TransactionGroup.renda,
        type: TransactionType.rendimento,
        ticker: 'HGLG11',
        assetClass: AssetClass.fiis,
        totalBrl: 161.00,
        feesBrl: 0.0,
        status: 'Confirmado',
        notes: 'Rendimento mensal FII',
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'tx_demo_8',
        ownerId: 'guest',
        date: '$prevY-08-20',
        group: TransactionGroup.renda,
        type: TransactionType.jcp,
        ticker: 'ITUB4',
        assetClass: AssetClass.acoesBr,
        totalBrl: 340.00,
        feesBrl: 0.0,
        status: 'Confirmado',
        notes: 'JCP ano anterior',
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'tx_demo_9',
        ownerId: 'guest',
        date: '$prevY-11-14',
        group: TransactionGroup.renda,
        type: TransactionType.rendimento,
        ticker: 'HGLG11',
        assetClass: AssetClass.fiis,
        totalBrl: 138.00,
        feesBrl: 0.0,
        status: 'Confirmado',
        notes: 'Rendimento FII ano anterior',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    return PortfolioSnapshot(
      assets: assets,
      transactions: transactions,
      customProducts: customProducts,
    );
  }

  @override
  Future<void> onDispose() async {
    await _controller.close();
  }
}
