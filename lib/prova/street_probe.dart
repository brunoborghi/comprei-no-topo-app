// Prova em aparelho do modo rua (Onda 0, tarefas 0.1 a 0.3).
// Descartável: vive só no branch prova/modo-rua e não vai para a main.
// Ligada por padrão neste branch; --dart-define=STREET_PROBE=false desliga.
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

const bool streetProbeEnabled = bool.fromEnvironment(
  'STREET_PROBE',
  defaultValue: true,
);

/// Marca o início do processo Dart, para medir a leitura na entrada a frio.
final Stopwatch streetProbeClock = Stopwatch();

class StreetProbeApp extends StatelessWidget {
  const StreetProbeApp({required this.onOpenApp, super.key});

  final Future<void> Function() onOpenApp;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: _ProbePage(onOpenApp: onOpenApp),
    );
  }
}

class _ProbePage extends StatefulWidget {
  const _ProbePage({required this.onOpenApp});

  final Future<void> Function() onOpenApp;

  @override
  State<_ProbePage> createState() => _ProbePageState();
}

class _ProbePageState extends State<_ProbePage> {
  final _network = NetworkInfo();
  final _auth = LocalAuthentication();
  final _log = <String>[];

  // Sal da sessão: deixa comparar duas leituras sem o registro carregar o
  // nome nem o identificador da rede.
  final String _salt = List.generate(
    16,
    (_) => Random.secure().nextInt(256),
  ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  String _screenName = '—';
  String _screenPoint = '—';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _readNetwork(label: 'entrada a frio', sinceStart: true);
  }

  void _add(String line) {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp = '${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
    setState(() => _log.add('$stamp  $line'));
  }

  String _mark(String? value) {
    if (value == null) return 'nulo';
    if (value.isEmpty) return 'vazio';
    final digest = sha256.convert(utf8.encode('$_salt\n$value')).toString();
    return 'presente (${value.length} car., marca ${digest.substring(0, 6)})';
  }

  String _markPoint(String? value) {
    if (value == '02:00:00:00:00:00') return 'falso 02:00:00:00:00:00';
    return _mark(value?.toLowerCase());
  }

  Future<void> _run(Future<void> Function() body) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await body();
    } on Object catch (error) {
      _add('ERRO ${error.runtimeType}: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _readNetwork({required String label, bool sinceStart = false}) {
    return _run(() async {
      final permission = await Permission.locationWhenInUse.status;
      final service = await Permission.locationWhenInUse.serviceStatus;
      final watch = Stopwatch()..start();
      String? name;
      String? point;
      String? failure;
      try {
        name = await _network.getWifiName();
        point = await _network.getWifiBSSID();
      } on Object catch (error) {
        failure = '${error.runtimeType}: $error';
      }
      watch.stop();
      final sinceProcess = streetProbeClock.elapsedMilliseconds;
      setState(() {
        _screenName = name ?? 'nulo';
        _screenPoint = point ?? 'nulo';
      });
      _add(
        'REDE [$label] permissão=${permission.name} '
        'localização=${service.name} '
        'nome=${_mark(name)} ponto=${_markPoint(point)} '
        'leitura=${watch.elapsedMilliseconds}ms'
        '${sinceStart ? ' desde_o_início=${sinceProcess}ms' : ''}'
        '${failure == null ? '' : ' falha=$failure'}',
      );
    });
  }

  Future<void> _askPermission() {
    return _run(() async {
      final before = await Permission.locationWhenInUse.status;
      final after = await Permission.locationWhenInUse.request();
      _add('PERMISSÃO antes=${before.name} depois=${after.name}');
    });
  }

  Future<void> _biometricsState() {
    return _run(() async {
      final can = await _auth.canCheckBiometrics;
      final supported = await _auth.isDeviceSupported();
      final kinds = await _auth.getAvailableBiometrics();
      _add(
        'BIOMETRIA estado: aparelho_tem=$can aceita_algum_bloqueio=$supported '
        'cadastradas=${kinds.map((k) => k.name).join(',')}',
      );
    });
  }

  Future<void> _authenticate({required bool biometricOnly}) {
    return _run(() async {
      final watch = Stopwatch()..start();
      try {
        final ok = await _auth.authenticate(
          localizedReason: 'Prova do modo rua',
          biometricOnly: biometricOnly,
        );
        _add(
          'BIOMETRIA só_biometria=$biometricOnly resultado=$ok '
          'em ${watch.elapsedMilliseconds}ms',
        );
      } on Object catch (error) {
        _add(
          'BIOMETRIA só_biometria=$biometricOnly '
          'ERRO ${error.runtimeType}: $error',
        );
      }
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _log.join('\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registro copiado, sem nome de rede.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prova do modo rua')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('0.1 Rede', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Na tela, só para conferir: $_screenName · $_screenPoint'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: _busy ? null : () => _readNetwork(label: 'manual'),
                child: const Text('Ler a rede'),
              ),
              OutlinedButton(
                onPressed: _busy ? null : _askPermission,
                child: const Text('Pedir permissão'),
              ),
              OutlinedButton(
                onPressed: openAppSettings,
                child: const Text('Ajustes do app'),
              ),
            ],
          ),
          const Divider(height: 32),
          Text('0.2 Biometria', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: _busy ? null : _biometricsState,
                child: const Text('Estado'),
              ),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () => _authenticate(biometricOnly: true),
                child: const Text('Pedir só biometria'),
              ),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _authenticate(biometricOnly: false),
                child: const Text('Pedir com senha (comparação)'),
              ),
            ],
          ),
          const Divider(height: 32),
          Text(
            '0.3 App normal',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: widget.onOpenApp,
            child: const Text('Abrir o Comprei no Topo'),
          ),
          const Divider(height: 32),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Registro',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(onPressed: _copy, child: const Text('Copiar')),
              TextButton(
                onPressed: () => setState(_log.clear),
                child: const Text('Limpar'),
              ),
            ],
          ),
          for (final line in _log.reversed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SelectableText(
                line,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
