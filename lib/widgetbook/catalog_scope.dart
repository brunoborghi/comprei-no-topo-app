import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  static Future<void> ensureReady() async {
    CntAssetLogo.offlineMonogramOnly = true;
  }

  @override
  State<CatalogScope> createState() => _CatalogScopeState();
}

class _CatalogScopeState extends State<CatalogScope> {
  late final SharedPreferences _prefs;
  late final ThemeCubit _themeCubit;
  late final PrivacyCubit _privacyCubit;
  late final A11yCubit _a11yCubit;
  late final AuthBloc _authBloc;
  var _ready = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await CatalogScope.ensureReady();
    _prefs = await SharedPreferences.getInstance();
    _themeCubit = ThemeCubit(_prefs);
    _privacyCubit = PrivacyCubit(_prefs);
    _a11yCubit = A11yCubit(_prefs);
    _authBloc = createCatalogAuthBloc();
    await _privacyCubit.setMasked(widget.masked);
    if (widget.compact) {
      await _a11yCubit.setDensity(AppDensityPreference.compacta);
    }
    if (!mounted) return;
    setState(() => _ready = true);
  }

  @override
  void didUpdateWidget(covariant CatalogScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_ready && oldWidget.masked != widget.masked) {
      _privacyCubit.setMasked(widget.masked);
    }
  }

  @override
  void dispose() {
    if (_ready) {
      _themeCubit.close();
      _privacyCubit.close();
      _a11yCubit.close();
      _authBloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const ColoredBox(color: Color(0xFF101114));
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
        BlocProvider<AuthBloc>.value(value: _authBloc),
      ],
      child: Theme(
        data: CntTheme.withDensity(base, compact: widget.compact),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: widget.textScale == 1
                ? MediaQuery.textScalerOf(context)
                : TextScaler.linear(widget.textScale),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
