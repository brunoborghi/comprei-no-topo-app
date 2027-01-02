import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';

/// Os textos da tela de bloqueio e do aviso de biometria. Nenhum leva apelido de rede, conta ou valor.
abstract final class StreetTexts {
  static const title = 'Modo rua';

  static const unlock = 'Desbloquear';
  static const usePasskey = 'Usar passkey';
  static const createPasskey = 'Criar passkey neste navegador';
  static const tryAgain = 'Tentar de novo';
  static const allowLocation = 'Permitir localização';
  static const signOut = 'Sair da conta';
  static const waiting = 'Aguardando…';

  static const requestReady = 'Seu pedido está pronto';
  static const requestConfirmed = 'Pedido confirmado.';
  static const confirm = 'Confirmar';

  /// A conta não respondeu e este aparelho não tem cópia.
  static const unread = 'Não foi possível ler o modo rua da sua conta.';

  static const openSettings = 'Abrir os ajustes';

  /// O que a pessoa liga fora do app.
  static const turnLocationOn =
      'Ligue a localização nos ajustes do aparelho e volte ao app.';
  static const enrollBiometrics =
      'Cadastre a biometria nos ajustes do aparelho e confirme-a em uma rede '
      'segura.';

  /// Onde a confirmação aparece, com o app aberto em rede segura.
  static const confirmBiometricsAt =
      'Lá, toque em "$confirmBiometrics" em Minha conta, na aba Segurança.';

  static const confirmBiometrics = 'Confirmar nova biometria';
  static const biometricsChanged =
      'A biometria deste aparelho mudou. Até você confirmar, o app não abre '
      'fora de uma rede segura.';
  static const biometricsConfirmed = 'Nova biometria confirmada.';

  static String reason(StreetReason reason, {required bool web}) =>
      switch (reason) {
        StreetReason.street => 'Você está fora de uma rede segura.',
        StreetReason.newPoint =>
          'Esta rede tem o nome de uma rede segura, mas o ponto de acesso é '
              'novo.',
        StreetReason.noPermission =>
          'Sem a permissão de localização, o app não consegue ler o Wi-Fi.',
        StreetReason.locationOff =>
          'Com a localização desligada, o app não consegue ler o Wi-Fi.',
        StreetReason.noBiometrics when web =>
          'Este navegador não tem como verificar que é você. Com o modo rua '
              'ligado, o app fica fechado aqui.',
        StreetReason.noBiometrics =>
          'Este aparelho não tem biometria cadastrada. Fora de uma rede '
              'segura, o app fica fechado.',
        StreetReason.biometricsLocked =>
          'A biometria está travada pelo sistema. Tente de novo em instantes.',
        StreetReason.biometricsChanged =>
          'A biometria deste aparelho mudou. Abra o app em uma rede segura '
              'para confirmar.',
        StreetReason.web =>
          'No navegador, o modo rua pede a passkey em toda abertura.',
      };
}
