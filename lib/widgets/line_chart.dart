// import 'package:flutter/material.dart';



// class SimpleLineChart extends StatelessWidget {
//   final List<charts.Series<dynamic, DateTime>> seriesList;
//   final bool animate;
//   const SimpleLineChart({Key? key, required this.seriesList, this.animate = false}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return charts.TimeSeriesChart(
//      List,
//       animate: animate,
//       dateTimeFactory: const charts.LocalDateTimeFactory(),
//       primaryMeasureAxis: const charts.NumericAxisSpec(
//         tickProviderSpec: charts.BasicNumericTickProviderSpec(zeroBound: false),
//       ),
//       defaultRenderer: charts.LineRendererConfig(includePoints: true),
//     );
//   }
// }
