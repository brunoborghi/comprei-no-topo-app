import 'package:comprei_no_topo_app/widgetbook/stories/action_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/app_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_assets.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_dividends.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_explore_fire_tax.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_issues.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_journey.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_market_news.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_risk_cerrado.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/brand_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/chart_new_a_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/chart_new_b_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/chart_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/crossing_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/data_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/feedback_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/income_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/habit_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/input_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/journey_chart_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/journey_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/layer_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/lens_a_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/lens_b_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/navigation_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/signature_a_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/surface_stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/trek_stories.dart';

final catalogStories = <CatalogStory>[
  ...actionStories,
  ...inputStories,
  ...navigationStories,
  ...dataStories,
  ...surfaceStories,
  ...feedbackStories,
  ...layerStories,
  ...appStories,
  ...brandStories,
  ...trekStories,
  ...chartStories,
  ...chartNewAStories,
  ...chartNewBStories,
  ...signatureAStories,
  ...lensAStories,
  ...lensBStories,
  ...journeyStories,
  ...crossingStories,
  ...incomeStories,
  ...habitStories,
  ...journeyChartStories,
  ...arrangeStories,
  ...assetsArrangeStories,
  ...dividendsArrangeStories,
  ...exploreFireTaxArrangeStories,
  ...issuesArrangeStories,
  ...journeyArrangeStories,
  ...marketNewsArrangeStories,
  ...riskCerradoArrangeStories,
];
