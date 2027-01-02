import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';

/// A faixa de uma contagem. O número nunca sai: linhas importadas ou posições
/// aproximam o tamanho da carteira.
CntBucket countBucket(int count) => switch (count) {
  <= 0 => CntBucket.v0,
  1 => CntBucket.v1,
  <= 5 => CntBucket.v25,
  <= 20 => CntBucket.v620,
  <= 100 => CntBucket.v21100,
  _ => CntBucket.v101,
};
