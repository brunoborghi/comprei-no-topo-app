import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
