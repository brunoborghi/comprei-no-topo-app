import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';

/// A organização das telas do titular: a cópia do aparelho e a do perfil.
abstract interface class LayoutStore {
  LayoutDocument get document;
  Stream<LayoutDocument> watch();

  /// Abre a cópia de [ownerId] neste aparelho, sem esperar a rede.
  void open(String ownerId);

  /// O perfil da conta sobrepõe a cópia do aparelho.
  Future<void> adopt(String ownerId, LayoutDocument cloud);

  /// Ninguém na conta: as telas voltam ao padrão. A cópia fica no aparelho.
  void close();

  ScreenLayout? read(String key, CntLayoutForm form);

  /// Grava só as superfícies em [changes]. Nulo volta ao padrão. Uma falha no
  /// perfil não desfaz o que está na tela.
  Future<Result<void>> write(
    CntLayoutForm form,
    Map<String, ScreenLayout?> changes,
  );

  Future<Result<void>> writeNav(NavLayout nav);

  /// Todas as telas e a navegação voltam ao padrão, nas duas formas.
  Future<Result<void>> resetAll();
}

/// O campo `layout` do perfil. Cada chamada termina quando o servidor confirma:
/// sem rede, fica pendente e segue quando ela voltar.
abstract interface class LayoutRemote {
  Future<void> write(
    String ownerId,
    CntLayoutForm form,
    Map<String, ScreenLayout?> changes,
  );
  Future<void> writeNav(String ownerId, NavLayout nav);
  Future<void> reset(String ownerId);
}
