import 'package:equatable/equatable.dart';

/// Aviso que o servidor grava quando um alerta dispara. O app só marca como lido
/// e apaga.
final class NoticeEntity extends Equatable {
  const NoticeEntity({
    required this.id,
    required this.ownerId,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.ticker,
    this.price,
    this.tradedAt,
    this.alertId,
    this.readAt,
  });

  final String id, ownerId;

  /// Texto da API, que define os valores. Um desconhecido continua na lista.
  final String kind;
  final String title, body;
  final DateTime createdAt;
  final String? ticker, alertId;

  /// Preço que disparou o alerta e a hora do negócio. É dinheiro público: não
  /// some com os valores ocultos.
  final double? price;
  final DateTime? tradedAt, readAt;

  bool get isRead => readAt != null;

  @override
  List<Object?> get props => [
    id,
    ownerId,
    kind,
    title,
    body,
    createdAt,
    ticker,
    alertId,
    price,
    tradedAt,
    readAt,
  ];
}
