import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Ostinato's identity mark: four unequal pulses, a visual metaphor for a
/// repeating rhythmic figure. The mark is drawn, not an image asset, so it
/// stays crisp on every display density.
class StudioBrand extends StatelessWidget {
  const StudioBrand({super.key, this.showSubtitle = true});

  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final StudioPalette palette = theme.extension<StudioPalette>()!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          label: 'Ostinato logo',
          child: CustomPaint(
            size: const Size(23, 22),
            painter: _PulseMarkPainter(color: palette.accent),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'OSTINATO',
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 12,
                letterSpacing: 2.3,
                fontWeight: FontWeight.w600,
                height: 1.05,
                color: palette.textPrimary,
              ),
            ),
            if (showSubtitle) ...<Widget>[
              const SizedBox(height: 3),
              Text(
                'DRUM NOTATION STUDIO',
                style: StudioTypography.overline(palette).copyWith(
                  fontSize: 7,
                  letterSpacing: 1.3,
                  color: palette.textDisabled,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _PulseMarkPainter extends CustomPainter {
  const _PulseMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const List<double> heights = <double>[8, 15, 11, 18];
    const List<double> x = <double>[1.5, 7.5, 13.5, 19.5];
    for (var i = 0; i < x.length; i++) {
      final double top = size.height - heights[i];
      canvas.drawLine(Offset(x[i], top), Offset(x[i], size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PulseMarkPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
