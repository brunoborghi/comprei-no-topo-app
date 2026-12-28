import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum CntIconSize {
  xs(CntSize.iconXs),
  sm(CntSize.iconSm),
  md(CntSize.iconMd),
  lg(CntSize.iconLg),
  xl(CntSize.iconXl);

  const CntIconSize(this.pixels);
  final double pixels;
}

/// Ícone num dos cinco tamanhos, na cor do texto em volta. Escolha o desenho em
/// [CntIcons]: o mesmo conceito tem sempre o mesmo ícone.
class CntIcon extends StatelessWidget {
  const CntIcon(
    this.icon, {
    super.key,
    this.size = CntIconSize.md,
    this.tone,
    this.label,
  });

  final IconData icon;
  final CntIconSize size;
  final CntTone? tone;

  /// Texto de leitor de tela. Sem ele o ícone é decorativo.
  final String? label;

  @override
  Widget build(BuildContext context) => Icon(
    icon,
    size: size.pixels,
    color:
        tone?.ink(context.cnt) ??
        DefaultTextStyle.of(context).style.color ??
        IconTheme.of(context).color,
    semanticLabel: label,
  );
}

/// Um ícone por conceito.
abstract final class CntIcons {
  static const register = LucideIcons.plus;
  static const edit = LucideIcons.pencil;
  static const delete = LucideIcons.trash2;
  static const search = LucideIcons.search;
  static const filter = LucideIcons.slidersHorizontal;
  static const sort = LucideIcons.arrowUpDown;
  static const refresh = LucideIcons.refreshCw;
  static const hideValues = LucideIcons.eyeOff;
  static const showValues = LucideIcons.eye;
  static const help = LucideIcons.circleQuestionMark;
  static const openElsewhere = LucideIcons.arrowUpRight;
  static const forward = LucideIcons.arrowRight;

  /// Gira ao abrir.
  static const expand = LucideIcons.chevronRight;
  static const close = LucideIcons.x;
  static const more = LucideIcons.ellipsis;
  static const download = LucideIcons.download;
  static const upload = LucideIcons.upload;
  static const copy = LucideIcons.copy;
  static const date = LucideIcons.calendar;
  static const time = LucideIcons.clock;
  static const warning = LucideIcons.triangleAlert;
  static const error = LucideIcons.circleX;
  static const success = LucideIcons.circleCheck;
  static const info = LucideIcons.info;
  static const up = LucideIcons.arrowUp;
  static const down = LucideIcons.arrowDown;
  static const flat = LucideIcons.minus;

  /// Nome do conceito e ícone, para a página de Ícones do catálogo.
  static const all = {
    'Registrar': register,
    'Editar': edit,
    'Apagar': delete,
    'Buscar': search,
    'Filtrar': filter,
    'Ordenar': sort,
    'Atualizar': refresh,
    'Ocultar valores': hideValues,
    'Mostrar valores': showValues,
    'Ajuda de termo': help,
    'Abrir em outro lugar': openElsewhere,
    'Seguir adiante': forward,
    'Abrir e fechar': expand,
    'Fechar': close,
    'Mais ações': more,
    'Baixar e exportar': download,
    'Importar': upload,
    'Copiar': copy,
    'Data': date,
    'Horário do dado': time,
    'Aviso': warning,
    'Erro': error,
    'Sucesso': success,
    'Informação': info,
    'Alta': up,
    'Baixa': down,
    'Estável': flat,
  };
}
