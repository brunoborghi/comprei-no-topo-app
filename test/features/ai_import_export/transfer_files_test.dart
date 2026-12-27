import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_export_encoder.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/usecases/read_transfer_file.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/transfer_fixture.dart';

class _Encoder extends Mock implements ExportEncoder {}

void main() {
  Future<void> tick() => Future<void>.delayed(Duration.zero);
  const read = ReadTransferFile();
  test(
    'E07 · o cancelamento libera a assinatura e descarta bytes incompletos',
    () async {
      final signal = CancellationSignal();
      final stream = StreamController<Uint8List>();
      addTearDown(stream.close);
      final work = read(ImportSource('x.csv', () => stream.stream), signal);
      stream.add(utf8.encode('1'));
      await tick();
      expect(stream.hasListener, isTrue);
      signal.cancel();
      expect((await work).dataOrNull, isNull);
      expect(stream.hasListener, isFalse);
    },
  );
  test('E07 · leitura completa concatena partes e rejeita vazio ou erro sem vazar caminho', () async {
    final complete = await read(
      ImportSource(
        'a.csv',
        () => Stream.fromIterable([utf8.encode('1'), utf8.encode('2')]),
      ),
      CancellationSignal(),
    );
    expect(utf8.decode(complete.dataOrNull!), '12');
    for (final source in [
      ImportSource('a.csv', () => const Stream.empty()),
      ImportSource('a.csv', () => Stream.error(Exception('/privado'))),
    ]) {
      final result = await read(source, CancellationSignal());
      expect(result.failureOrNull, isA<ImportParseFailure>());
      expect(result.failureOrNull!.message, isNot(contains('privado')));
    }
  });
  late TestTransferFiles files;
  late LocalExportEncoder encoder;
  const portfolio = PortfolioSnapshot();
  setUp(() {
    files = TestTransferFiles();
    encoder = LocalExportEncoder(
      LocalFileParserAndExporter(const PortfolioExportService()),
    );
  });
  test('E07 · cinco formatos compartilham o arquivo com nome, tipo e bytes preservados', () async {
    final bloc = FileExportBloc(files, encoder);
    addTearDown(bloc.close);
    for (final format in ExportFormat.values) {
      final done = bloc.stream.firstWhere((s) => !s.busy);
      bloc.add(PortfolioFileRequested(portfolio, format));
      await done;
      expect(bloc.state.status, FileExportStatus.delivered);
      final doc = files.shared.last;
      expect(doc.name, bloc.state.name);
      expect(doc.bytes, isNotEmpty);
      if (format == ExportFormat.xlsxMultiSheet) {
        expect(doc.bytes.take(2), [80, 75]);
        expect(doc.mimeType, contains('spreadsheetml'));
      } else if (format == ExportFormat.jsonBackup) {
        expect(doc.mimeType, 'application/json');
        expect(jsonDecode(utf8.decode(doc.bytes)), isA<Map>());
      } else {
        expect(doc.mimeType, 'text/csv;charset=utf-8');
        expect(doc.bytes.take(3), [239, 187, 191]);
      }
    }
    expect(files.shared, hasLength(5));
    expect(files.saved, isEmpty);
  });
  test(
    'E07 · cancelar preparação bloqueia o destino e o retorno tardio',
    () async {
      final slow = _Encoder();
      final wait = Completer<Result<TransferDocument>>();
      when(() => slow.backup('A')).thenAnswer((_) => wait.future);
      when(() => slow.backup('B')).thenAnswer((_) => encoder.backup('B'));
      final bloc = FileExportBloc(files, slow);
      addTearDown(bloc.close);
      bloc.add(const ResetBackupRequested('A'));
      await tick();
      bloc.add(const FileExportCancelled());
      await tick();
      expect(bloc.state.status, FileExportStatus.cancelled);
      bloc.add(const ResetBackupRequested('B'));
      await tick();
      wait.complete(await encoder.backup('A'));
      await tick();
      expect(utf8.decode(files.saved.single.bytes), 'B');
      expect(bloc.state.status, FileExportStatus.delivered);
    },
  );
  test(
    'E07 · duplo toque e fechamento não repetem nem confirmam entrega pendente',
    () async {
      final bloc = FileExportBloc(files, encoder);
      files.pending = Completer<Result<FileDelivery>>();
      bloc.add(const ResetBackupRequested('{"x":"ação"}'));
      bloc.add(const ResetBackupRequested('outro'));
      await tick();
      expect(utf8.decode(files.saved.single.bytes), '{"x":"ação"}');
      expect(files.saved.single.name, startsWith('backup-carteira-'));
      expect(files.shared, isEmpty);
      await bloc.close();
      files.pending!.complete(const Success(FileDelivery.delivered));
      await tick();
      expect(bloc.state.status, FileExportStatus.delivering);
    },
  );
  test(
    'E07 · cancelamento, falta de recibo e falha de escrita são distintos',
    () async {
      final bloc = FileExportBloc(files, encoder);
      addTearDown(bloc.close);
      for (final (result, status) in <(Result<FileDelivery>, FileExportStatus)>[
        (const Success(FileDelivery.dismissed), FileExportStatus.cancelled),
        (const Success(FileDelivery.unconfirmed), FileExportStatus.unconfirmed),
        (const Err(FileFailure(message: 'erro')), FileExportStatus.failed),
      ]) {
        files.result = result;
        final done = bloc.stream.firstWhere((s) => !s.busy);
        bloc.add(
          const PortfolioFileRequested(portfolio, ExportFormat.csvExtrato),
        );
        await done;
        expect(bloc.state.status, status);
        expect(bloc.state.failure, result.failureOrNull);
      }
    },
  );
}
