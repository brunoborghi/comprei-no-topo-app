import 'package:web/web.dart' as web;

// This flag is per-tab and contains no account or portfolio information.
const _maskKey = 'cnt.maskOnPullReload';

void reloadPage({required bool masked}) {
  try {
    if (masked) {
      web.window.sessionStorage.setItem(_maskKey, '1');
    } else {
      web.window.sessionStorage.removeItem(_maskKey);
    }
  } catch (_) {
    // A browser can deny access to storage in private mode.
  }
  web.window.location.reload();
}

bool consumeMaskedReload() {
  try {
    final storage = web.window.sessionStorage;
    final masked = storage.getItem(_maskKey) == '1';
    if (masked) storage.removeItem(_maskKey);
    return masked;
  } catch (_) {
    return false;
  }
}
