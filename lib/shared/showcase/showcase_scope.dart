import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// O que as seções do app leem do contexto, de mentira: nada é lido do aparelho,
/// da conta nem da rede, e nada é gravado. Os valores ficam à vista mesmo para
/// quem os oculta: os números não são de ninguém.
class ShowcaseScope extends StatelessWidget {
  const ShowcaseScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider<PrivacyCubit>(
    create: (_) => _ShowcasePrivacy(),
    child: AssetLogoScope(
      logos: null,
      sessionKey: null,
      child: CntVoice(
        playful: false,
        child: CntReadings(shown: false, child: child),
      ),
    ),
  );
}

final class _ShowcasePrivacy extends Cubit<bool> implements PrivacyCubit {
  _ShowcasePrivacy() : super(false);

  @override
  bool get isMasked => false;

  @override
  Future<void> setMasked(bool masked) async {}

  @override
  Future<void> toggle() async {}
}
