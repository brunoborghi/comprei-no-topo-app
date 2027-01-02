import 'package:comprei_no_topo_app/widgetbook/stories/screens/administracao.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/avisos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_achados.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_carta.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_e_se.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_espelho.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_perguntas.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/entrada.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/entrada_miniaturas.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/explorar.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/independencia.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/mercado.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/modo_rua.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/moldura.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama_calendario.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama_curva.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama_noticias.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/plataforma.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/proventos_extrato.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_controle.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_fii.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_noticias.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_opcoes.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_resultados.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_tese.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/registro.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/registro_antes.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/travessia.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/visao_geral.dart';

/// Telas do catálogo, na ordem do menu. Cada área escreve no próprio arquivo.
const screenStories = <ScreenStory>[
  ...visaoGeralScreens,
  ...bussolaAchadosScreens,
  ...bussolaCartaScreens,
  ...bussolaPerguntasScreens,
  ...bussolaEspelhoScreens,
  ...bussolaESeScreens,
  ...ativosScreens,
  ...raioXScreens,
  ...raioXResultadosScreens,
  ...raioXFiiScreens,
  ...raioXControleScreens,
  ...raioXOpcoesScreens,
  ...raioXNoticiasScreens,
  ...raioXTeseScreens,
  ...registroScreens,
  ...registroAntesScreens,
  ...proventosExtratoScreens,
  ...riscoScreens,
  ...mercadoScreens,
  ...panoramaScreens,
  ...panoramaNoticiasScreens,
  ...panoramaCalendarioScreens,
  ...panoramaCurvaScreens,
  ...avisosScreens,
  ...explorarScreens,
  ...independenciaScreens,
  ...impostoScreens,
  ...travessiaScreens,
  ...entradaScreens,
  ...entradaMiniaturasScreens,
  ...modoRuaScreens,
  ...molduraScreens,
  ...plataformaScreens,
  ...administracaoScreens,
];
