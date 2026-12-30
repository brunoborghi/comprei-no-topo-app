import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_auth.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _stay(CntPathTarget _) {}

/// Catalog chrome: local cubits only. No Firebase, Cloud Run or login.
class CatalogScope extends StatefulWidget {
  const CatalogScope({
    super.key,
    required this.child,
    this.masked = false,
    this.compact = false,
    this.highContrast = false,
    this.textScale = 1,
  });

  final Widget child;
  final bool masked;
  final bool compact;
  final bool highContrast;
  final double textScale;

  @override
  State<CatalogScope> createState() => _CatalogScopeState();
}

class _CatalogScopeState extends State<CatalogScope> {
  late final ThemeCubit _themeCubit;
  late final PrivacyCubit _privacyCubit;
  late final A11yCubit _a11yCubit;
  late final LensCubit _lensCubit;
  late final BenchCubit _benchCubit;
  late final AuthBloc _authBloc;
  var _ready = false;
  var _masked = false;
  var _compact = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  /// Junta o que a história pede e os controles globais do catálogo.
  void _sync() {
    final settings = CatalogSettings.maybeOf(context);
    final masked = widget.masked || (settings?.masked ?? false);
    final compact = widget.compact || (settings?.compact ?? false);
    if (_ready && masked != _masked) _privacyCubit.setMasked(masked);
    if (_ready && compact != _compact) _setDensity(compact);
    _masked = masked;
    _compact = compact;
  }

  Future<void> _setDensity(bool compact) => _a11yCubit.setDensity(
    compact ? AppDensityPreference.compacta : AppDensityPreference.confortavel,
  );

  Future<void> _bootstrap() async {
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    _themeCubit = ThemeCubit(prefs);
    _privacyCubit = PrivacyCubit(prefs);
    _a11yCubit = A11yCubit(prefs);
    _lensCubit = LensCubit(prefs);
    _benchCubit = BenchCubit(prefs);
    _authBloc = createCatalogAuthBloc();
    await _privacyCubit.setMasked(_masked);
    if (_compact) await _setDensity(true);
    if (!mounted) return;
    setState(() => _ready = true);
  }

  @override
  void didUpdateWidget(covariant CatalogScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    if (_ready) {
      _themeCubit.close();
      _privacyCubit.close();
      _a11yCubit.close();
      _lensCubit.close();
      _benchCubit.close();
      _authBloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return ColoredBox(color: CntColors.dark.canvas);
    }

    final inherited = Theme.of(context);
    final brightness = inherited.brightness;
    final highContrast =
        widget.highContrast ||
        (inherited.extension<CntColors>()?.highContrast ?? false);
    final base = brightness == Brightness.light
        ? CntTheme.light(highContrast: highContrast)
        : CntTheme.dark(highContrast: highContrast);

    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: _themeCubit),
        BlocProvider<PrivacyCubit>.value(value: _privacyCubit),
        BlocProvider<A11yCubit>.value(value: _a11yCubit),
        BlocProvider<LensCubit>.value(value: _lensCubit),
        BlocProvider<BenchCubit>.value(value: _benchCubit),
        BlocProvider<AuthBloc>.value(value: _authBloc),
      ],
      child: Theme(
        data: CntTheme.withDensity(base, compact: _compact),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: widget.textScale == 1
                ? MediaQuery.textScalerOf(context)
                : TextScaler.linear(widget.textScale),
          ),
          child: BlocSelector<A11yCubit, A11yState, (bool, bool)>(
            selector: (state) => (state.playfulTone, state.chartReadings),
            builder: (_, copy) => CntVoice(
              playful: copy.$1,
              child: CntReadings(
                shown: copy.$2,
                // No catálogo os caminhos aparecem e não levam a lugar nenhum.
                child: CntPathOpener(
                  onOpen: _stay,
                  child: CntJourneySignals(
                    crossings: 2,
                    missingToNextStepPct: 20,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
