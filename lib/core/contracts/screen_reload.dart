/// Relê a carteira e as cotações da sessão atual, sem recarregar a página.
abstract interface class ScreenReload {
  Future<void> reload();
}
