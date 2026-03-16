import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../app_theme.dart';
import '../services/api_service.dart';

// ─── Severity Badge ───────────────────────────────────────────────────────────
class SeverityBadge extends StatelessWidget {
  final int severityLevel;
  final String label;

  const SeverityBadge({
    super.key,
    required this.severityLevel,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.severityColor(severityLevel);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Probability Bar Row ──────────────────────────────────────────────────────
class ProbabilityRow extends StatelessWidget {
  final String label;
  final double probability;
  final bool isHighlighted;

  const ProbabilityRow({
    super.key,
    required this.label,
    required this.probability,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final barColor =
        isHighlighted ? AppTheme.accent : AppTheme.textSecondary.withOpacity(0.5);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color:
                      isHighlighted ? AppTheme.textPrimary : AppTheme.textSecondary,
                  fontWeight:
                      isHighlighted ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              Text(
                '${(probability * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 13,
                  color:
                      isHighlighted ? AppTheme.accent : AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearPercentIndicator(
            percent: probability.clamp(0.0, 1.0),
            lineHeight: 6,
            backgroundColor: AppTheme.surfaceAlt,
            progressColor: barColor,
            barRadius: const Radius.circular(4),
            padding: EdgeInsets.zero,
            animation: true,
            animationDuration: 600,
          ),
        ],
      ),
    );
  }
}

// ─── Confidence Ring ──────────────────────────────────────────────────────────
class ConfidenceRing extends StatelessWidget {
  final double confidence;
  final int severityLevel;

  const ConfidenceRing({
    super.key,
    required this.confidence,
    required this.severityLevel,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.severityColor(severityLevel);
    return CircularPercentIndicator(
      radius: 60,
      lineWidth: 10,
      percent: confidence.clamp(0.0, 1.0),
      backgroundColor: AppTheme.surfaceAlt,
      progressColor: color,
      animation: true,
      animationDuration: 800,
      circularStrokeCap: CircularStrokeCap.round,
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${(confidence * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'conf.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Result Card ──────────────────────────────────────────────────────────────
class ResultCard extends StatelessWidget {
  final PredictionResult result;

  const ResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DIAGNOSIS',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        result.predictedClass,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SeverityBadge(
                        severityLevel: result.severityLevel,
                        label: result.predictedClass,
                      ),
                    ],
                  ),
                ),
                ConfidenceRing(
                  confidence: result.confidence,
                  severityLevel: result.severityLevel,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Description
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 16,
                    color: AppTheme.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      result.description,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Probability breakdown
            const Text(
              'CLASS PROBABILITIES',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            ...result.allProbabilities.entries.map(
              (e) => ProbabilityRow(
                label: e.key,
                probability: e.value,
                isHighlighted: e.key == result.predictedClass,
              ),
            ),

            const SizedBox(height: 16),

            // Disclaimer
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 16, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'For research purposes only. Not a substitute for clinical diagnosis.',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Server Status Indicator ──────────────────────────────────────────────────
class ServerStatusDot extends StatelessWidget {
  final bool? isOnline;

  const ServerStatusDot({super.key, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final color = isOnline == null
        ? AppTheme.textSecondary
        : isOnline!
            ? AppTheme.severityNone
            : AppTheme.severityModerate;

    final label = isOnline == null
        ? 'Checking...'
        : isOnline!
            ? 'Server Online'
            : 'Server Offline';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}