import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/instrument.dart';
import '../../domain/entities/note.dart';
import '../layout/notation_geometry.dart';
import '../painters/note_marker_painter.dart';

/// Pinned voice labels beside the scrollable notation canvas. The row heights
/// come from [NotationGeometry], so rail labels and note rows can never drift.
class InstrumentRail extends StatelessWidget {
  const InstrumentRail({
    super.key,
    required this.geometry,
    required this.palette,
    this.height,
  });

  final NotationGeometry geometry;
  final StudioPalette palette;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SizedBox(
      width: geometry.rowLabelWidth,
      height: height ?? geometry.contentHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(
            right: BorderSide(
              color: palette.borderStrong.withValues(alpha: 0.7),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: geometry.gridTop,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    geometry.isCompact ? AppSpacing.md : AppSpacing.lg,
                    0,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Text(
                    'VOICE',
                    style: StudioTypography.overline(
                      palette,
                      color: palette.textDisabled,
                    ),
                  ),
                ),
              ),
            ),
            for (var index = 0; index < geometry.instruments.length; index++)
              _InstrumentRow(
                instrument: geometry.instruments[index],
                rowHeight: geometry.rowHeight,
                palette: palette,
                padding: EdgeInsets.symmetric(
                  horizontal: geometry.isCompact ? 10 : AppSpacing.lg,
                ),
                theme: theme,
              ),
          ],
        ),
      ),
    );
  }
}

class _InstrumentRow extends StatelessWidget {
  const _InstrumentRow({
    required this.instrument,
    required this.rowHeight,
    required this.palette,
    required this.padding,
    required this.theme,
  });

  final DrumInstrument instrument;
  final double rowHeight;
  final StudioPalette palette;
  final EdgeInsets padding;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: rowHeight,
      padding: padding,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: palette.gridSecondary.withValues(alpha: 0.55)),
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              instrument.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: palette.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Semantics(
            label: '${instrument.name} notehead',
            child: CustomPaint(
              size: const Size.square(18),
              painter: _InstrumentGlyphPainter(
                instrument: instrument,
                palette: palette,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InstrumentGlyphPainter extends CustomPainter {
  const _InstrumentGlyphPainter({
    required this.instrument,
    required this.palette,
  });

  final DrumInstrument instrument;
  final StudioPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    NoteMarkerPainter.paint(
      canvas: canvas,
      center: size.center(Offset.zero),
      instrument: instrument,
      articulation: NoteArticulation.normal,
      palette: palette,
      color: palette.textSecondary,
    );
  }

  @override
  bool shouldRepaint(covariant _InstrumentGlyphPainter oldDelegate) {
    return oldDelegate.instrument != instrument ||
        oldDelegate.palette != palette;
  }
}
