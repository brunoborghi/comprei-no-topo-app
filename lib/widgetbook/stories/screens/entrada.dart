import 'package:comprei_no_topo_app/app/landing.dart';
import 'package:comprei_no_topo_app/core/contracts/api_health.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/copy/measurement_copy.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_account_button.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_page.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_route.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_auth.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Entrada e conta.
const entradaScreens = <ScreenStory>[
  ScreenStory('Entrada', [
    ScreenState('Partida', _partida),
    ScreenState('Euforia', _euforia),
    ScreenState('Topo', _topo),
    ScreenState('Arrependimento', _arrependimento),
    ScreenState('Paciência', _paciencia),
    ScreenState('Novo topo', _novoTopo),
    ScreenState('Chegada', _chegada),
    ScreenState('Celular, na Chegada', _phone),
    ScreenState('Chegada, entrando', _arrivalBusy),
    ScreenState('Chegada, com erro', _arrivalFailed),
  ]),
  ScreenStory('Entrada e acesso', [
    ScreenState('Pronta', _signIn),
    ScreenState('Conferindo a sessão', _checking),
    ScreenState('Entrando', _signingIn),
    ScreenState('Falha ao entrar', _failed),
    ScreenState('Acesso restrito', _forbidden),
    ScreenState('Boas-vindas', _welcome),
  ]),
  ScreenStory('Conta', [
    ScreenState('Pronta', _account),
    ScreenState('Valores ocultos', _account, masked: true),
    ScreenState('Carregando a carteira', _accountLoading),
    ScreenState('Falha ao carregar', _accountFailed),
    ScreenState('Sem conexão', _accountOffline),
    ScreenState('Desconectada', _accountSignedOut),
    ScreenState('Medição ligada', _accountMeasured),
    ScreenState('Medição desligada', _accountUnmeasured),
  ]),
];

const _owner = 'catalogo';

final _guest = AuthState(
  status: AuthStatus.guest,
  session: AuthSessionEntity.guest(),
);
final _signedIn = AuthState(
  status: AuthStatus.authenticated,
  preferenceStatus: 'confirmed',
  lastPreferenceSync: DateTime(2026, 12, 29, 9, 12),
  session: AuthSessionEntity(
    mode: AuthSessionMode.authenticated,
    hasExistingCloudProfile: true,
    profile: UserProfileEntity.guest().copyWith(
      ownerId: _owner,
      displayName: 'Marina Duarte',
      email: 'marina@exemplo.com',
      initials: 'MD',
    ),
  ),
);

const _ready = PortfolioState(
  ownerId: _owner,
  isAuthenticated: true,
  status: PortfolioLoadStatus.ready,
  snapshot: PortfolioSnapshot(
    revision: 128,
    projectionRevision: 128,
    targetRevision: 3,
    lastProjectionAt: '2026-12-29T12:10:00Z',
  ),
);
const _loading = PortfolioState(
  ownerId: _owner,
  isAuthenticated: true,
  status: PortfolioLoadStatus.loading,
);
const _unread = PortfolioState(
  ownerId: _owner,
  isAuthenticated: true,
  status: PortfolioLoadStatus.failure,
  readFailed: true,
);

Widget _partida(BuildContext _) => const LandingPreview(LandingStop.partida);
Widget _euforia(BuildContext _) => const LandingPreview(LandingStop.euforia);
Widget _topo(BuildContext _) => const LandingPreview(LandingStop.topo);
Widget _arrependimento(BuildContext _) =>
    const LandingPreview(LandingStop.arrependimento);
Widget _paciencia(BuildContext _) =>
    const LandingPreview(LandingStop.paciencia);
Widget _novoTopo(BuildContext _) => const LandingPreview(LandingStop.novoTopo);
Widget _chegada(BuildContext _) => const LandingPreview(LandingStop.chegada);
Widget _arrivalBusy(BuildContext _) =>
    const LandingPreview(LandingStop.chegada, busy: true);
Widget _arrivalFailed(BuildContext _) =>
    LandingPreview(LandingStop.chegada, error: const NetworkFailure().message);
Widget _phone(BuildContext context) => ColoredBox(
  color: context.cnt.canvas,
  child: Center(
    child: SizedBox.fromSize(
      size: _phoneSize,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(size: _phoneSize),
        child: const LandingPreview(LandingStop.chegada),
      ),
    ),
  ),
);

const _phoneSize = Size(390, 844);

Widget _signIn(BuildContext _) => EntrancePreview(_guest);
Widget _checking(BuildContext _) => EntrancePreview(AuthState.initial());
Widget _signingIn(BuildContext _) =>
    EntrancePreview(_guest.copyWith(status: AuthStatus.authenticating));
Widget _failed(BuildContext _) => EntrancePreview(
  _guest.copyWith(errorMessage: const NetworkFailure().message),
);
Widget _forbidden(BuildContext _) => EntrancePreview(
  AuthState(
    status: AuthStatus.forbidden,
    session: AuthSessionEntity.forbidden(
      email: 'marina@exemplo.com',
      reason: CntFailureCopy.noAccess,
    ),
  ),
);
Widget _welcome(BuildContext _) => const CatalogWelcomePreview();

Widget _account(BuildContext _) => AccountPreview(_signedIn);
Widget _accountMeasured(BuildContext _) =>
    AccountPreview(_signedIn, toMeasurement: true);
Widget _accountUnmeasured(BuildContext _) => AccountPreview(
  _signedIn.copyWith(
    session: AuthSessionEntity(
      mode: AuthSessionMode.authenticated,
      hasExistingCloudProfile: true,
      profile: _signedIn.session.profile.copyWith(analyticsEnabled: false),
    ),
  ),
  toMeasurement: true,
);
Widget _accountLoading(BuildContext _) =>
    AccountPreview(_signedIn, portfolio: _loading);
Widget _accountFailed(BuildContext _) =>
    AccountPreview(_signedIn, portfolio: _unread);
Widget _accountOffline(BuildContext _) =>
    AccountPreview(_signedIn, health: HealthLoadStatus.offline);
Widget _accountSignedOut(BuildContext _) =>
    AccountPreview(_guest, portfolio: const PortfolioState());

/// A entrada aberta em [stop], com as miniaturas.
class LandingPreview extends StatelessWidget {
  const LandingPreview(this.stop, {super.key, this.busy = false, this.error});

  final LandingStop stop;
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) => BlocProvider<AuthBloc>(
    key: ValueKey((stop, busy, error)),
    create: (_) => _StillAuth(_guest),
    child: LandingRoute(
      child: LandingPage(
        isBusy: busy,
        errorMessage: error,
        start: stop,
        showcase: const AppLandingShowcase(),
      ),
    ),
  );
}

/// O portão de entrada parado em [auth].
class EntrancePreview extends StatelessWidget {
  const EntrancePreview(this.auth, {super.key});

  final AuthState auth;

  @override
  Widget build(BuildContext context) => BlocProvider<AuthBloc>(
    key: ValueKey(auth),
    create: (_) => _StillAuth(auth),
    child: const AuthLoginGate(
      showcase: AppLandingShowcase(),
      child: SizedBox.shrink(),
    ),
  );
}

/// O painel "Minha conta" aberto, com a conta e a carteira dadas.
class AccountPreview extends StatelessWidget {
  const AccountPreview(
    this.auth, {
    super.key,
    this.portfolio = _ready,
    this.health = HealthLoadStatus.online,
    this.toMeasurement = false,
  });

  final AuthState auth;
  final PortfolioState portfolio;
  final HealthLoadStatus health;

  /// Abre já rolado até "Ajudar a melhorar o app".
  final bool toMeasurement;

  @override
  Widget build(BuildContext context) => MultiProvider(
    key: ValueKey((auth, portfolio, health, toMeasurement)),
    providers: [
      BlocProvider<AuthBloc>(create: (_) => _StillAuth(auth)),
      BlocProvider<ApiHealthCubit>(create: (_) => _StillHealth(health)),
      BlocProvider<_StillPortfolio>(create: (_) => _StillPortfolio(portfolio)),
      Provider<PortfolioFeed>(
        create: (context) => PortfolioFeed(context.read<_StillPortfolio>()),
      ),
      Provider<PortfolioRefresh>.value(value: const _NoActions()),
      Provider<PortfolioMaintenance>.value(value: const _NoActions()),
    ],
    // O painel abre neste navegador para enxergar os provedores acima.
    child: HeroControllerScope.none(
      child: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => _OpenAccount(toMeasurement: toMeasurement),
        ),
      ),
    ),
  );
}

class _OpenAccount extends StatefulWidget {
  const _OpenAccount({required this.toMeasurement});
  final bool toMeasurement;

  @override
  State<_OpenAccount> createState() => _OpenAccountState();
}

class _OpenAccountState extends State<_OpenAccount> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AuthControlSheet.show(context, useRootNavigator: false);
      if (widget.toMeasurement) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
      }
    });
  }

  /// O painel é outra rota: a chave é achada a partir do navegador.
  void _reveal() {
    if (!mounted) return;
    void visit(Element element) {
      if (element.widget case CntPreferenceSwitch(
        title: MeasurementCopy.title,
      )) {
        Scrollable.ensureVisible(element, alignment: .5);
      } else {
        element.visitChildren(visit);
      }
    }

    (Navigator.of(context).context as Element).visitChildren(visit);
  }

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.cnt.canvas, child: const SizedBox.expand());
}

const _repository = CatalogAuthRepository();

class _StillAuth extends AuthBloc {
  _StillAuth(this.state)
    : super(
        _repository,
        const SignInWithGoogleUseCase(_repository),
        const ContinueAsGuestUseCase(_repository),
        const SignOutUseCase(_repository),
      );

  @override
  final AuthState state;

  @override
  void add(AuthEvent event) {}
}

class _StillHealth extends ApiHealthCubit {
  _StillHealth(HealthLoadStatus status)
    : state = ApiHealthState(status: status),
      super(const _NoProbe());

  @override
  final ApiHealthState state;

  @override
  Future<void> checkHealth() async {}
}

class _NoProbe implements ApiHealthProbe {
  const _NoProbe();

  @override
  HealthCheck start() =>
      HealthCheck(Future.value(const Err(NetworkFailure())), () {});
}

class _StillPortfolio extends Cubit<PortfolioView> {
  _StillPortfolio(super.initialState);
}

class _NoActions implements PortfolioRefresh, PortfolioMaintenance {
  const _NoActions();

  @override
  void retry(PortfolioView origin) {}
  @override
  void reloadAfterImport(PortfolioView origin) {}
  @override
  void requestQuotes({Object? markets, Object? symbols}) {}
  @override
  void reconcile(PortfolioView origin) {}
}
