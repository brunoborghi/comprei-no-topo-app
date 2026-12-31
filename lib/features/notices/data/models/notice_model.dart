import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';

/// Nulo quando falta o que identifica o aviso: um documento ruim não derruba a
/// lista.
NoticeEntity? noticeFromFirestore(String id, Map<String, dynamic> map) {
  final owner = jsonText(map['ownerId']);
  final title = jsonText(map['title']);
  final created = _date(map['createdAt']);
  if (owner == null || title == null || created == null) return null;
  return NoticeEntity(
    id: id,
    ownerId: owner,
    kind: jsonText(map['kind']) ?? '',
    title: title,
    body: jsonText(map['body']) ?? '',
    createdAt: created,
    ticker: jsonText(map['ticker'])?.toUpperCase(),
    price: jsonNumber(map['price']),
    tradedAt: _date(map['tradedAt']),
    alertId: jsonText(map['alertId']),
    readAt: _date(map['readAt']),
  );
}

DateTime? _date(Object? raw) => switch (raw) {
  final Timestamp value => value.toDate().toUtc(),
  _ => null,
};
