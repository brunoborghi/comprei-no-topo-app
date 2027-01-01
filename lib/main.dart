import 'package:comprei_no_topo_app/app/app.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/firebase_options.dart';
import 'package:comprei_no_topo_app/prova/street_probe.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  streetProbeClock.start();
  WidgetsFlutterBinding.ensureInitialized();
  if (streetProbeEnabled) {
    // Prova do modo rua: a tela de prova abre primeiro e o app normal só
    // sobe pelo botão dela.
    runApp(const StreetProbeApp(onOpenApp: _startApp));
    return;
  }
  await _startApp();
}

Future<void> _startApp() async {
  LucideIcons.forceCompileTimeTreeShaking();
  await initializeDateFormatting('pt_BR');
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await configureDependencies();
  runApp(const CompreiNoTopoApp());
}
