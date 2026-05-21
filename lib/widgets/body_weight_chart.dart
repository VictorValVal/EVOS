import 'package:evos/models/body_progress.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class BodyWeightChart extends StatelessWidget {
  final List<BodyProgress> progress;
  final String title;
  final bool showPhotos;

  const BodyWeightChart({
    super.key,
    required this.progress,
    required this.title,
    this.showPhotos = true,
  });

  @override
  Widget build(BuildContext context) {
    if (progress.length < 2) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Añade al menos 2 registros para ver la gráfica.'),
        ),
      );
    }

    final values = progress.map((item) => item.weight).toList();

    final minWeight = values.reduce((a, b) => a < b ? a : b);
    final maxWeight = values.reduce((a, b) => a > b ? a : b);

    final minY = minWeight - 3;
    final maxY = maxWeight + 3;

    final spots = List.generate(
      progress.length,
      (index) => FlSpot(index.toDouble(), progress[index].weight),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 320,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final chartWidth = constraints.maxWidth;
                    final chartHeight = constraints.maxHeight;

                    return Stack(
                      children: [
                        LineChart(
                          LineChartData(
                            minY: minY,
                            maxY: maxY,
                            gridData: const FlGridData(show: true),
                            titlesData: const FlTitlesData(
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(show: true),
                            lineBarsData: [
                              LineChartBarData(
                                spots: spots,
                                isCurved: true,
                                barWidth: 3,
                                dotData: const FlDotData(show: true),
                              ),
                            ],
                          ),
                        ),

                        if (showPhotos)
                          ...List.generate(progress.length, (index) {
                            final item = progress[index];

                            if (item.photoUrl == null ||
                                item.photoUrl!.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            final x = progress.length == 1
                                ? chartWidth / 2
                                : (index / (progress.length - 1)) *
                                    chartWidth;

                            final normalizedY =
                                (item.weight - minY) / (maxY - minY);

                            final y = chartHeight -
                                (normalizedY * chartHeight);

                            return Positioned(
                              left: (x - 18).clamp(0, chartWidth - 36),
                              top: (y - 50).clamp(0, chartHeight - 36),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: Image.network(
                                    item.photoUrl!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}