import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted page size for lists that still paginate. Default is 10.
@lazySingleton
class PageSizeCubit extends Cubit<int> {
  PageSizeCubit(this._prefs) : super(read(_prefs));

  static const String prefsKey = 'comprei_no_topo_page_size';
  static const List<int> options = [10, 20, 50];

  final SharedPreferences _prefs;

  static int read(SharedPreferences prefs) {
    final stored = prefs.getInt(prefsKey);
    return options.contains(stored) ? stored! : 10;
  }

  Future<void> setPageSize(int size) async {
    final next = options.contains(size) ? size : 10;
    if (state == next) return;
    emit(next);
    await _prefs.setInt(prefsKey, next);
  }
}

int watchPageSize(BuildContext context) {
  try {
    return context.watch<PageSizeCubit>().state;
  } catch (_) {
    return 10;
  }
}

int readPageSize(BuildContext context) {
  try {
    return context.read<PageSizeCubit>().state;
  } catch (_) {
    return 10;
  }
}
