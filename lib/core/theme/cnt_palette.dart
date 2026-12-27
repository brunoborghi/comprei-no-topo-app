import 'package:material_ui/material_ui.dart';

/// Rampa primitiva de doze passos, no tema escuro e no claro. O índice 0 é o
/// passo 1 da especificação.
@immutable
class CntRamp {
  const CntRamp({required this.dark, required this.light});

  final List<Color> dark, light;
}

/// Cores primitivas do design system. Só `CntColors` e `CntChartTheme` leem
/// daqui: widgets usam a cor pelo papel, em `context.cnt`.
///
/// Passos: 1 a 3 fundos, 4 a 6 bordas, 7 e 8 preenchimento sólido e seu hover,
/// 9 e 10 texto e ícone e seu hover, 11 e 12 texto sobre fundo suave. Em
/// [neutral] cada passo tem nome próprio, anotado ao lado.
///
/// O comentário de cada cor traz claridade, croma e matiz em OKLCH.
abstract final class CntPalette {
  /// Matiz 285, croma mínimo.
  static const neutral = CntRamp(
    dark: [
      Color(0xFF08080B), // 0.136 0.007 285 · chrome
      Color(0xFF0B0B0E), // 0.151 0.006 286 · fieldWell
      Color(0xFF0E0E12), // 0.166 0.008 285 · canvas
      Color(0xFF131318), // 0.189 0.010 285 · surface
      Color(0xFF19191E), // 0.216 0.010 286 · card
      Color(0xFF212127), // 0.250 0.011 286 · elevated
      Color(0xFF28282F), // 0.280 0.013 286 · overlay
      Color(0xFF3C3C44), // 0.359 0.014 286 · borda sólida
      Color(0xFF62626B), // 0.499 0.014 286 · textDisabled
      Color(0xFF91919B), // 0.660 0.015 286 · textTertiary
      Color(0xFFB9BAC2), // 0.791 0.011 280 · textSecondary
      Color(0xFFF1F1F4), // 0.959 0.004 286 · textPrimary
    ],
    light: [
      Color(0xFFFAFAFC), // 0.986 0.003 286 · fieldWell
      Color(0xFFF5F5F8), // 0.971 0.004 286 · canvas
      Color(0xFFF0F0F3), // 0.956 0.004 286 · elevated
      Color(0xFFE7E7EC), // 0.929 0.007 286 · chrome
      Color(0xFFDDDDE3), // 0.899 0.008 286 · borda sólida
      Color(0xFFD0D0D6), // 0.859 0.008 286 · borda sólida
      Color(0xFFB6B7BE), // 0.781 0.010 280 · textDisabled
      Color(0xFF919199), // 0.659 0.012 286 · data.outros
      Color(0xFF6D6E77), // 0.540 0.014 281 · textTertiary
      Color(0xFF54545E), // 0.450 0.016 286 · textSecondary
      Color(0xFF34343D), // 0.329 0.016 285 · reserva
      Color(0xFF1A1A21), // 0.221 0.014 285 · textPrimary
    ],
  );

  /// Matiz 293.
  static const violet = CntRamp(
    dark: [
      Color(0xFF171225), // 0.199 0.038 295
      Color(0xFF1E1832), // 0.231 0.049 293
      Color(0xFF281F44), // 0.270 0.067 293
      Color(0xFF332656), // 0.310 0.084 293
      Color(0xFF40316B), // 0.361 0.097 293
      Color(0xFF54408B), // 0.431 0.120 293
      Color(0xFF7B3AEC), // 0.539 0.246 293
      Color(0xFF8852F7), // 0.590 0.232 293
      Color(0xFFAF97FF), // 0.740 0.148 293
      Color(0xFFC6B9FE), // 0.821 0.097 293
      Color(0xFFDFD8FE), // 0.900 0.052 294
      Color(0xFFEFECFE), // 0.951 0.024 294
    ],
    light: [
      Color(0xFFFAF9FE), // 0.984 0.007 295
      Color(0xFFF4F3FE), // 0.968 0.015 290
      Color(0xFFEBE8FF), // 0.940 0.031 292
      Color(0xFFE0DAFF), // 0.905 0.051 293
      Color(0xFFD4CAFE), // 0.864 0.072 294
      Color(0xFFC0B0FE), // 0.799 0.110 293
      Color(0xFF6725CC), // 0.469 0.230 293
      Color(0xFF5D0FBE), // 0.430 0.230 293
      Color(0xFF5D25B8), // 0.440 0.209 293
      Color(0xFF4B089C), // 0.370 0.199 293
      Color(0xFF401384), // 0.339 0.168 293
      Color(0xFF270D52), // 0.251 0.115 293
    ],
  );

  /// Matiz 162.
  static const green = CntRamp(
    dark: [
      Color(0xFF041B11), // 0.200 0.036 163
      Color(0xFF012416), // 0.231 0.049 162
      Color(0xFF002F1D), // 0.270 0.059 162
      Color(0xFF003B25), // 0.311 0.069 161
      Color(0xFF004A30), // 0.361 0.080 162
      Color(0xFF015F3F), // 0.429 0.094 162
      Color(0xFF048A5E), // 0.560 0.122 162
      Color(0xFF049B6A), // 0.610 0.133 162
      Color(0xFF4BDBA0), // 0.800 0.150 162
      Color(0xFF93EEC2), // 0.880 0.108 162
      Color(0xFFB7EDD0), // 0.901 0.068 161
      Color(0xFFDCF6E8), // 0.950 0.033 162
    ],
    light: [
      Color(0xFFF5FCF8), // 0.985 0.009 161
      Color(0xFFEAF9F0), // 0.969 0.020 160
      Color(0xFFD8F3E4), // 0.940 0.035 161
      Color(0xFFC3EBD6), // 0.906 0.050 162
      Color(0xFFAAE1C5), // 0.864 0.069 162
      Color(0xFF84D1AB), // 0.800 0.094 162
      Color(0xFF00764F), // 0.500 0.110 162
      Color(0xFF036946), // 0.461 0.101 162
      Color(0xFF00764F), // 0.500 0.110 162
      Color(0xFF015F3F), // 0.429 0.094 162
      Color(0xFF01432C), // 0.339 0.073 162
      Color(0xFF002A19), // 0.252 0.056 161
    ],
  );

  /// Matiz 15.
  static const rose = CntRamp(
    dark: [
      Color(0xFF260D10), // 0.200 0.042 14
      Color(0xFF321014), // 0.229 0.055 15
      Color(0xFF44131A), // 0.270 0.075 15
      Color(0xFF561621), // 0.310 0.094 15
      Color(0xFF6B1D2A), // 0.361 0.110 15
      Color(0xFF8A2537), // 0.429 0.135 15
      Color(0xFFCB304F), // 0.560 0.190 15
      Color(0xFFD9485F), // 0.610 0.180 15
      Color(0xFFFC7182), // 0.720 0.170 15
      Color(0xFFFE9FA6), // 0.800 0.113 15
      Color(0xFFFED1D3), // 0.900 0.051 15
      Color(0xFFFEE9E9), // 0.951 0.023 18
    ],
    light: [
      Color(0xFFFFF8F8), // 0.985 0.007 17
      Color(0xFFFEF1F1), // 0.968 0.014 17
      Color(0xFFFEE4E5), // 0.940 0.029 15
      Color(0xFFFED3D5), // 0.904 0.048 15
      Color(0xFFFEC0C3), // 0.865 0.071 15
      Color(0xFFFE9FA6), // 0.800 0.113 15
      Color(0xFFC01242), // 0.519 0.200 15
      Color(0xFFAF0039), // 0.479 0.192 15
      Color(0xFFB6143F), // 0.501 0.190 15
      Color(0xFF970030), // 0.430 0.172 15
      Color(0xFF6D0020), // 0.340 0.136 15
      Color(0xFF470011), // 0.253 0.101 16
    ],
  );

  /// Matiz 85.
  static const amber = CntRamp(
    dark: [
      Color(0xFF1E1402), // 0.199 0.037 82
      Color(0xFF271B00), // 0.231 0.047 86
      Color(0xFF332400), // 0.271 0.056 85
      Color(0xFF3F2D00), // 0.310 0.064 85
      Color(0xFF4F3900), // 0.360 0.074 84
      Color(0xFF664B00), // 0.430 0.088 85
      Color(0xFFC79608), // 0.701 0.142 85
      Color(0xFFD7A629), // 0.751 0.143 85
      Color(0xFFF7C243), // 0.840 0.150 85
      Color(0xFFFEE1A4), // 0.920 0.084 85
      Color(0xFFF3DBAB), // 0.900 0.068 84
      Color(0xFFF9EDD6), // 0.950 0.033 84
    ],
    light: [
      Color(0xFFFDFAF3), // 0.985 0.010 87
      Color(0xFFFAF4E6), // 0.968 0.020 88
      Color(0xFFF6EAD2), // 0.940 0.034 85
      Color(0xFFEFDEBA), // 0.905 0.051 86
      Color(0xFFE8D09F), // 0.866 0.069 85
      Color(0xFFD9B976), // 0.799 0.093 85
      Color(0xFF9A7403), // 0.581 0.118 85
      Color(0xFF8C6802), // 0.539 0.110 84
      Color(0xFF856302), // 0.520 0.106 85
      Color(0xFF6D5001), // 0.450 0.092 84
      Color(0xFF483400), // 0.339 0.069 85
      Color(0xFF2D1F00), // 0.250 0.051 84
    ],
  );

  /// Matiz 235.
  static const sky = CntRamp(
    dark: [
      Color(0xFF061823), // 0.200 0.033 238
      Color(0xFF04202E), // 0.230 0.043 234
      Color(0xFF002A3F), // 0.270 0.059 237
      Color(0xFF00354C), // 0.310 0.065 234
      Color(0xFF00435F), // 0.361 0.076 234
      Color(0xFF03577A), // 0.431 0.090 235
      Color(0xFF037EAF), // 0.560 0.118 235
      Color(0xFF028EC5), // 0.610 0.129 235
      Color(0xFF55C4FE), // 0.780 0.130 235
      Color(0xFF9DDAFE), // 0.859 0.080 235
      Color(0xFFBBE5FF), // 0.901 0.056 235
      Color(0xFFDEF2FE), // 0.950 0.027 234
    ],
    light: [
      Color(0xFFF5FBFF), // 0.985 0.008 237
      Color(0xFFEAF7FF), // 0.969 0.017 234
      Color(0xFFD7EFFF), // 0.939 0.033 237
      Color(0xFFC0E6FD), // 0.905 0.051 235
      Color(0xFFA6DBFA), // 0.865 0.070 234
      Color(0xFF7FC8F2), // 0.800 0.094 235
      Color(0xFF006C97), // 0.501 0.106 235
      Color(0xFF006086), // 0.461 0.097 234
      Color(0xFF006C97), // 0.501 0.106 235
      Color(0xFF03577A), // 0.431 0.090 235
      Color(0xFF003D58), // 0.340 0.073 235
      Color(0xFF002538), // 0.250 0.054 236
    ],
  );

  /// Matiz 180.
  static const teal = CntRamp(
    dark: [
      Color(0xFF011B17), // 0.200 0.034 181
      Color(0xFF00231E), // 0.230 0.041 181
      Color(0xFF002E27), // 0.270 0.049 179
      Color(0xFF013931), // 0.309 0.056 180
      Color(0xFF00483E), // 0.360 0.065 180
      Color(0xFF005D51), // 0.429 0.078 180
      Color(0xFF098777), // 0.560 0.100 180
      Color(0xFF1D9785), // 0.609 0.104 180
      Color(0xFF2BDAC1), // 0.800 0.138 180
      Color(0xFF89EDDA), // 0.879 0.099 180
      Color(0xFFB1ECDF), // 0.899 0.062 180
      Color(0xFFDAF6EF), // 0.951 0.031 179
    ],
    light: [
      Color(0xFFF4FCFA), // 0.985 0.009 180
      Color(0xFFE7F9F5), // 0.968 0.020 181
      Color(0xFFD4F3EC), // 0.940 0.034 180
      Color(0xFFBCEBE1), // 0.904 0.050 181
      Color(0xFF9FE2D4), // 0.864 0.070 180
      Color(0xFF72D2C0), // 0.800 0.095 180
      Color(0xFF046D5F), // 0.480 0.086 180
      Color(0xFF006154), // 0.441 0.080 179
      Color(0xFF046D5F), // 0.480 0.086 180
      Color(0xFF01574C), // 0.410 0.074 180
      Color(0xFF004239), // 0.340 0.062 180
      Color(0xFF002822), // 0.248 0.045 180
    ],
  );

  /// Matiz 255.
  static const blue = CntRamp(
    dark: [
      Color(0xFF0F1720), // 0.201 0.022 252
      Color(0xFF131E2B), // 0.231 0.030 253
      Color(0xFF18273A), // 0.269 0.041 255
      Color(0xFF1E3149), // 0.309 0.050 255
      Color(0xFF273E5C), // 0.360 0.060 256
      Color(0xFF335177), // 0.429 0.073 255
      Color(0xFF2D74CA), // 0.559 0.151 255
      Color(0xFF4284D6), // 0.610 0.142 255
      Color(0xFF93BEF5), // 0.791 0.091 255
      Color(0xFFB9D7FE), // 0.870 0.063 255
      Color(0xFFCCE0F9), // 0.900 0.041 254
      Color(0xFFE6EFFC), // 0.949 0.020 257
    ],
    light: [
      Color(0xFFF7FAFE), // 0.984 0.006 255
      Color(0xFFEEF5FF), // 0.968 0.015 257
      Color(0xFFDFEDFF), // 0.941 0.029 255
      Color(0xFFCBE2FF), // 0.905 0.047 254
      Color(0xFFB5D5FF), // 0.864 0.068 255
      Color(0xFF91C1FE), // 0.800 0.101 255
      Color(0xFF1762B6), // 0.500 0.150 255
      Color(0xFF0256A9), // 0.460 0.150 255
      Color(0xFF2E69B2), // 0.519 0.131 255
      Color(0xFF1C5598), // 0.450 0.124 255
      Color(0xFF07376C), // 0.340 0.104 255
      Color(0xFF052143), // 0.249 0.072 255
    ],
  );

  /// Matiz 215.
  static const cyan = CntRamp(
    dark: [
      Color(0xFF04191E), // 0.199 0.029 215
      Color(0xFF012128), // 0.228 0.039 215
      Color(0xFF002C35), // 0.270 0.048 215
      Color(0xFF013741), // 0.310 0.054 214
      Color(0xFF004552), // 0.360 0.064 216
      Color(0xFF005A6A), // 0.430 0.076 215
      Color(0xFF0389A0), // 0.580 0.102 215
      Color(0xFF1F99B0), // 0.631 0.104 214
      Color(0xFF6EE4FF), // 0.861 0.112 215
      Color(0xFFBFF2FF), // 0.930 0.055 215
      Color(0xFFB6E8F5), // 0.900 0.054 215
      Color(0xFFDCF3FA), // 0.949 0.026 218
    ],
    light: [
      Color(0xFFF4FCFE), // 0.986 0.009 214
      Color(0xFFE7F8FC), // 0.968 0.019 213
      Color(0xFFD4F1F9), // 0.940 0.032 216
      Color(0xFFBCE9F4), // 0.906 0.049 214
      Color(0xFFA0DEEE), // 0.864 0.066 216
      Color(0xFF75CDE2), // 0.801 0.090 215
      Color(0xFF00768A), // 0.521 0.092 215
      Color(0xFF03697B), // 0.480 0.084 215
      Color(0xFF08899F), // 0.580 0.101 214
      Color(0xFF047386), // 0.511 0.089 215
      Color(0xFF003F4B), // 0.339 0.060 215
      Color(0xFF00272F), // 0.251 0.044 215
    ],
  );

  /// Matiz 335.
  static const magenta = CntRamp(
    dark: [
      Color(0xFF1F111C), // 0.202 0.031 335
      Color(0xFF281524), // 0.228 0.040 335
      Color(0xFF371B31), // 0.270 0.056 335
      Color(0xFF45223E), // 0.311 0.068 335
      Color(0xFF562C4D), // 0.361 0.078 336
      Color(0xFF703965), // 0.431 0.098 335
      Color(0xFFAD459B), // 0.559 0.170 335
      Color(0xFFBC58A9), // 0.611 0.162 335
      Color(0xFFD789C6), // 0.730 0.123 335
      Color(0xFFE5ACD8), // 0.810 0.088 335
      Color(0xFFF6D1ED), // 0.900 0.055 335
      Color(0xFFFBE8F6), // 0.950 0.028 335
    ],
    light: [
      Color(0xFFFEF8FD), // 0.985 0.009 331
      Color(0xFFFFEFFB), // 0.968 0.023 334
      Color(0xFFFFE1F7), // 0.941 0.044 335
      Color(0xFFFECFF3), // 0.906 0.070 334
      Color(0xFFFEB9EE), // 0.865 0.104 335
      Color(0xFFF897E4), // 0.800 0.150 335
      Color(0xFF9F268D), // 0.500 0.191 335
      Color(0xFF921581), // 0.461 0.190 335
      Color(0xFFA0258D), // 0.501 0.192 335
      Color(0xFF860D76), // 0.430 0.182 335
      Color(0xFF620056), // 0.340 0.151 335
      Color(0xFF3D0335), // 0.250 0.105 335
    ],
  );

  /// Matiz 50.
  static const orange = CntRamp(
    dark: [
      Color(0xFF231006), // 0.198 0.037 49
      Color(0xFF2F1505), // 0.230 0.050 51
      Color(0xFF401A02), // 0.270 0.069 49
      Color(0xFF502100), // 0.311 0.082 50
      Color(0xFF632A00), // 0.359 0.096 50
      Color(0xFF7F3800), // 0.429 0.114 50
      Color(0xFFC85D02), // 0.600 0.159 50
      Color(0xFFD66F2A), // 0.650 0.151 50
      Color(0xFFFC9252), // 0.761 0.150 50
      Color(0xFFFFB891), // 0.840 0.098 50
      Color(0xFFFFD4BD), // 0.901 0.058 50
      Color(0xFFFEEADF), // 0.950 0.026 51
    ],
    light: [
      Color(0xFFFEF9F6), // 0.985 0.007 53
      Color(0xFFFEF2EB), // 0.969 0.016 53
      Color(0xFFFFE5D8), // 0.940 0.034 48
      Color(0xFFFFD6C0), // 0.905 0.055 50
      Color(0xFFFEC4A4), // 0.865 0.079 50
      Color(0xFFFCA675), // 0.800 0.121 50
      Color(0xFFB65400), // 0.560 0.148 50
      Color(0xFFA54B00), // 0.520 0.138 50
      Color(0xFFBA5702), // 0.570 0.149 50
      Color(0xFF9C4700), // 0.499 0.132 50
      Color(0xFF5C2600), // 0.341 0.091 49
      Color(0xFF3A1500), // 0.249 0.067 49
    ],
  );

  /// Matiz 90.
  static const yellow = CntRamp(
    dark: [
      Color(0xFF1D1500), // 0.200 0.041 91
      Color(0xFF261B00), // 0.229 0.047 88
      Color(0xFF312500), // 0.271 0.055 90
      Color(0xFF3D2E00), // 0.310 0.063 89
      Color(0xFF4C3B00), // 0.361 0.074 90
      Color(0xFF634D00), // 0.431 0.088 90
      Color(0xFFC09910), // 0.699 0.140 90
      Color(0xFFCFA939), // 0.750 0.133 90
      Color(0xFFF8C829), // 0.851 0.165 90
      Color(0xFFFFE6A3), // 0.930 0.089 90
      Color(0xFFF1DDA6), // 0.901 0.074 90
      Color(0xFFF8EED4), // 0.950 0.036 89
    ],
    light: [
      Color(0xFFFDFAF1), // 0.985 0.012 92
      Color(0xFFFBF4E2), // 0.968 0.025 89
      Color(0xFFF7EBCA), // 0.941 0.045 90
      Color(0xFFF1DEAD), // 0.904 0.067 89
      Color(0xFFEAD08B), // 0.864 0.092 90
      Color(0xFFDDBA56), // 0.800 0.125 90
      Color(0xFF9C7C03), // 0.600 0.122 90
      Color(0xFF8E7002), // 0.559 0.114 90
      Color(0xFFAB8704), // 0.639 0.130 90
      Color(0xFF927302), // 0.570 0.116 90
      Color(0xFF463600), // 0.341 0.070 90
      Color(0xFF2B2000), // 0.250 0.051 90
    ],
  );

  /// Matiz 128.
  static const lime = CntRamp(
    dark: [
      Color(0xFF13180C), // 0.200 0.024 127
      Color(0xFF18200F), // 0.230 0.033 129
      Color(0xFF202A12), // 0.268 0.043 128
      Color(0xFF283517), // 0.309 0.052 128
      Color(0xFF33431D), // 0.359 0.063 128
      Color(0xFF435827), // 0.431 0.078 128
      Color(0xFF658732), // 0.579 0.120 128
      Color(0xFF759647), // 0.630 0.113 128
      Color(0xFFB2D18C), // 0.821 0.098 128
      Color(0xFFD1E8B6), // 0.901 0.071 128
      Color(0xFFD6E4C6), // 0.900 0.043 128
      Color(0xFFEAF1E2), // 0.949 0.021 127
    ],
    light: [
      Color(0xFFF9FBF6), // 0.985 0.007 124
      Color(0xFFF2F6EC), // 0.967 0.014 125
      Color(0xFFE6EFDD), // 0.940 0.026 129
      Color(0xFFD8E5CA), // 0.905 0.039 128
      Color(0xFFC9DAB5), // 0.866 0.053 128
      Color(0xFFB1C797), // 0.801 0.070 128
      Color(0xFF567428), // 0.519 0.109 128
      Color(0xFF4B691A), // 0.481 0.111 128
      Color(0xFF657F43), // 0.561 0.091 128
      Color(0xFF526A32), // 0.491 0.086 128
      Color(0xFF2D3F11), // 0.341 0.073 128
      Color(0xFF1B260A), // 0.250 0.049 128
    ],
  );

  static const Map<String, CntRamp> ramps = {
    'neutral': neutral,
    'violet': violet,
    'green': green,
    'rose': rose,
    'amber': amber,
    'sky': sky,
    'teal': teal,
    'blue': blue,
    'cyan': cyan,
    'magenta': magenta,
    'orange': orange,
    'yellow': yellow,
    'lime': lime,
  };
}
