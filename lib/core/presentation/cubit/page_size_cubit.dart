import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Persisted page size for lists that still paginate. Default is 10.
@injectable
class PageSizeCubit extends Cubit<int> {
  PageSizeCubit(this._prefs) : super(_prefs.pageSize);

  static const options = DevicePreferences.pageSizes;
  final DevicePreferences _prefs;

  Future<void> setPageSize(int size) async {
    final next = DevicePreferences.validPageSize(size);
    if (state == next) return;
    emit(next);
    await _prefs.setPageSize(next);
  }
}

int watchPageSize(BuildContext context) {
  try {
    return context.select((PageSizeCubit c) => c.state);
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
