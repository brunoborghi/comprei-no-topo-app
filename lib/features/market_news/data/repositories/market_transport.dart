import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_reads.dart';
import 'package:dio/dio.dart';

Future<T> withMarketRead<T>(
  MarketRead? read,
  Future<T> Function(CancelToken? token) fetch,
) async {
  if (read == null) return fetch(null);
  final token = read.fresh ? FreshReadToken() : CancelToken();
  final detach = read.onCancel(() => token.cancel());
  try {
    return await fetch(token);
  } finally {
    detach();
  }
}
