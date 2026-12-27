part of 'dividends_ledger_page.dart';

class DividendKpiCard extends StatelessWidget {
  const DividendKpiCard({
    super.key,
    required this.topLeft,
    this.topRight,
    this.mainWidget,
    this.bottomWidget,
    this.compact = false,
    this.icon,
    this.featured = false,
  });

  final String topLeft;
  final Widget? topRight;
  final Widget? mainWidget;
  final Widget? bottomWidget;
  final bool compact;
  final IconData? icon;
  final bool featured;

  @override
  Widget build(BuildContext context) => CntMetric(
    loadingArea: SkeletonArea.ledger,
    label: topLeft,
    icon: icon,
    tone: featured ? CntCardTone.featured : CntCardTone.standard,
    value: mainWidget,
    caption: Wrap(
      spacing: compact ? 6 : 10,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [?topRight, ?bottomWidget],
    ),
  );
}
