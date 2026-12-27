import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/ledger_bloc.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

void main() {
  test(
    'A composição cria um extrato por painel e invalida a geração anterior',
    () async {
      SharedPreferences.setMockInitialValues({});
      await configureDependencies();
      addTearDown(getIt.reset);
      final auth = _Auth();
      final user = _User();
      when(() => user.uid).thenReturn('test-user');
      when(() => auth.currentUser).thenReturn(user);
      final access = SessionAccess.forAuth(auth);
      final generation = access.begin(user.uid);
      expect(access.approve(user.uid, generation), isTrue);
      final dio = Dio();
      addTearDown(dio.close);
      final requests = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: const {
                  'queryId': 'q1',
                  'currency': 'BRL',
                  'complete': true,
                  'revision': 3,
                  'knownCount': 0,
                  'totalCount': 0,
                  'unpriced': 0,
                  'omitted': 0,
                  'knownAmountBrl': 0,
                  'rows': <Object?>[],
                  'months': <Object?>[],
                },
              ),
            );
          },
        ),
      );
      getIt.pushNewScope(
        init: (scope) {
          scope.registerSingleton<FirebaseAuth>(auth);
          scope.registerSingleton<Dio>(dio);
        },
      );
      final first = getIt<LedgerBloc>();
      final second = getIt<LedgerBloc>();
      addTearDown(first.close);
      addTearDown(second.close);
      expect(first, isNot(same(second)));
      final loaded = first.stream.firstWhere((s) => !s.busy);
      first.add(
        const LedgerRequested(LedgerFilters(view: LedgerView.transactions)),
      );
      expect((await loaded).page?.queryId, 'q1');
      expect(requests.single.path, '/api/v1/portfolio/ledger');
      expect(requests.single.extra['expectedOwnerId'], user.uid);
      expect(requests.single.extra['sessionGeneration'], generation);
      final masked = first.stream.firstWhere((s) => s.masked);
      await getIt<PrivacyCubit>().setMasked(true);
      expect((await masked).canExport, isFalse);
      access.invalidate();
      final next = access.begin(user.uid);
      expect(access.approve(user.uid, next), isTrue);
      final denied = second.stream.firstWhere((s) => s.failure != null);
      second.add(const LedgerRequested(LedgerFilters(view: LedgerView.rights)));
      expect((await denied).page, isNull);
      expect(requests, hasLength(1));
    },
  );
}
