import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/syllabus/models/syllabus_draft.dart';
import '../../../domain/syllabus/models/syllabus_file.dart';
import '../../../domain/syllabus/models/syllabus_reading.dart';
import '../../../generated/l10n.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/default_snackbar.dart';
import '../activities/activities_entry.dart';
import '../syllabus_review/syllabus_review_entry.dart';
import 'syllabus_upload_bloc.dart';
import 'syllabus_upload_effect.dart';
import 'syllabus_upload_state.dart';

class SyllabusUploadScreen extends StatefulWidget {
  const SyllabusUploadScreen({super.key});

  @override
  State<SyllabusUploadScreen> createState() => _SyllabusUploadScreenState();
}

class _SyllabusUploadScreenState extends State<SyllabusUploadScreen> {
  late final SyllabusUploadBloc _bloc;
  StreamSubscription<SyllabusUploadEffect>? _effectSubscription;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<SyllabusUploadBloc>(context);
    _effectSubscription = _bloc.effectStream.listen(_handleEffect);
  }

  @override
  void dispose() {
    _effectSubscription?.cancel();
    super.dispose();
  }

  void _handleEffect(SyllabusUploadEffect effect) {
    if (!mounted) return;
    switch (effect) {
      case SyllabusUploadErrorEffect():
        AppSnackBar.show(
          context,
          effect.message ?? S.of(context).somethingWentWrong,
          variant: AppSnackBarVariant.error,
        );
    }
  }

  Future<void> _review(SyllabusFile file, SyllabusDraft draft) async {
    final saved = await context.push<int>(
      SyllabusReviewEntry.path,
      extra: draft,
    );
    if (!mounted || saved == null) return;
    _bloc.markSaved(file, saved);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyllabusUploadBloc, SyllabusUploadState>(
      builder: (context, state) {
        final onPick = state.isPicking ? null : _bloc.pickFile;

        return Scaffold(
          appBar: AppBar(title: Text(S.of(context).syllabusTitle)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (state.uploads.isEmpty)
                _PickArea(onTap: onPick)
              else
                _PickAnother(onTap: onPick),
              const SizedBox(height: 16),
              for (final upload in state.uploads)
                Padding(
                  key: ValueKey(upload.file.id),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _UploadTile(
                    upload: upload,
                    onRemove: () => _bloc.remove(upload.file),
                    onRetry: () => _bloc.retry(upload.file),
                    onReview: switch (upload.draftToReview) {
                      final draft? when state.reviewsFromTiles => () => _review(
                        upload.file,
                        draft,
                      ),
                      _ => null,
                    },
                  ),
                ),
              const SizedBox(height: 4),
              const _Notes(),
            ],
          ),
          bottomNavigationBar: _BottomBar(
            state: state,
            onPick: onPick,
            onReview: _review,
            onSeeActivities: () => context.go(ActivitiesEntry.path),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------

class _PickArea extends StatelessWidget {
  final VoidCallback? onTap;

  const _PickArea({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return _DashedButton(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          const _SyllabusSheet(progress: 0.6, width: 72),
          const SizedBox(height: 24),
          Text(
            s.syllabusPickTitle,
            textAlign: TextAlign.center,
            style: context.typography.title,
          ),
          const SizedBox(height: 8),
          Text(
            s.syllabusPickMessage,
            textAlign: TextAlign.center,
            style: context.typography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _PickAnother extends StatelessWidget {
  final VoidCallback? onTap;

  const _PickAnother({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return _DashedButton(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_rounded, size: 20, color: colors.primary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              S.of(context).syllabusPickAnother,
              style: context.typography.button.copyWith(color: colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _DashedButton extends StatelessWidget {
  static const _radius = 20.0;

  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Widget child;

  const _DashedButton({
    required this.onTap,
    required this.padding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      enabled: onTap != null,
      child: CustomPaint(
        foregroundPainter: _DashedBorderPainter(
          color: colors.primary.withValues(alpha: 0.5),
          radius: _radius,
        ),
        child: Material(
          color: colors.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(_radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: padding,
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _UploadTile extends StatelessWidget {
  final SyllabusUpload upload;
  final VoidCallback onRemove;
  final VoidCallback onRetry;

  /// Null when there is nothing to review, or when the bottom button does it.
  final VoidCallback? onReview;

  const _UploadTile({
    required this.upload,
    required this.onRemove,
    required this.onRetry,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;
    final file = upload.file;
    final reading = upload.reading;
    final onReview = this.onReview;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      decoration: BoxDecoration(
        color: colors.surfaceColor,
        border: Border.all(color: colors.borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _SyllabusSheet(
              width: 44,
              progress: switch (reading) {
                SyllabusReadingInProgress(:final progress) => progress,
                SyllabusReadingDone() => 1,
                SyllabusReadingFailed() => 0,
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reading is SyllabusReadingDone
                        ? reading.disciplineName
                        : file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: typography.body.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reading is SyllabusReadingDone
                        ? file.name
                        : _formatSize(context, file.sizeInBytes),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: typography.caption,
                  ),
                  const SizedBox(height: 8),
                  switch (reading) {
                    SyllabusReadingInProgress(:final progress) => Text(
                      s.syllabusReading((progress * 100).round()),
                      style: typography.caption,
                    ),
                    SyllabusReadingDone(:final dateCount) =>
                      switch (upload.savedCount) {
                        final savedCount? => _Outcome(
                          icon: Icons.check_circle_rounded,
                          color: colors.success,
                          label: s.syllabusSaved(savedCount),
                        ),
                        _ when dateCount == 0 => _Outcome(
                          icon: Icons.event_busy_rounded,
                          color: colors.warning,
                          label: s.syllabusDatesFound(0),
                        ),
                        _ => _Outcome(
                          icon: Icons.event_available_rounded,
                          color: colors.primary,
                          label: s.syllabusDatesFound(dateCount),
                        ),
                      },
                    SyllabusReadingFailed() => _Outcome(
                      icon: Icons.error_rounded,
                      color: colors.error,
                      label: s.syllabusFailed,
                    ),
                  },
                  if (reading is SyllabusReadingFailed)
                    _TileAction(label: s.tryAgain, onPressed: onRetry),
                  if (reading is SyllabusReadingDone &&
                      reading.dateCount == 0) ...[
                    const SizedBox(height: 4),
                    Text(s.syllabusNoDatesHint, style: typography.caption),
                  ],
                  if (onReview != null)
                    _TileAction(label: s.syllabusReview, onPressed: onReview),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: s.syllabusRemove(file.name),
            icon: Icon(
              Icons.close_rounded,
              size: 20,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSize(BuildContext context, int bytes) {
    final kilobytes = bytes / 1024;
    if (kilobytes < 1024) return '${kilobytes.round()} KB';
    final locale = Localizations.localeOf(context).toString();
    return '${NumberFormat('0.0', locale).format(kilobytes / 1024)} MB';
  }
}

// ---------------------------------------------------------------------------

/// Outlined, so it looks like a button: as plain text it went unnoticed.
class _TileAction extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _TileAction({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton(onPressed: onPressed, child: Text(label)),
    );
  }
}

// ---------------------------------------------------------------------------

/// How a reading ended. Pops in, so a finished file is noticed.
class _Outcome extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _Outcome({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.4, end: 1),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              label,
              style: context.typography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _Notes extends StatelessWidget {
  const _Notes();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Column(
      children: [
        _Note(icon: Icons.lock_outline_rounded, text: s.syllabusPrivacyNote),
        const SizedBox(height: 12),
        _Note(icon: Icons.fact_check_outlined, text: s.syllabusOfficialNote),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _Note extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Note({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: context.colors.textSecondary),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: context.typography.caption)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

/// The next step, whatever it is: pick a PDF, review its dates or see what was
/// saved. The review comes before the rest, since nothing is saved without it.
class _BottomBar extends StatelessWidget {
  final SyllabusUploadState state;
  final VoidCallback? onPick;
  final void Function(SyllabusFile file, SyllabusDraft draft) onReview;
  final VoidCallback onSeeActivities;

  const _BottomBar({
    required this.state,
    required this.onPick,
    required this.onReview,
    required this.onSeeActivities,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (state.isReading) {
      return BottomActionBar(label: s.syllabusWaiting, onPressed: null);
    }

    final next = state.nextToReview;
    final draft = next?.draftToReview;
    if (next != null && draft != null) {
      return BottomActionBar(
        label: s.syllabusReview,
        onPressed: () => onReview(next.file, draft),
        message: s.syllabusReadyToReview(
          draft.activities.length,
          draft.disciplineName,
        ),
      );
    }

    if (state.savedCount > 0) {
      return BottomActionBar(
        label: s.syllabusSeeActivities,
        onPressed: onSeeActivities,
        message: s.syllabusSaved(state.savedCount),
      );
    }
    return BottomActionBar(label: s.syllabusPick, onPressed: onPick);
  }
}

// ---------------------------------------------------------------------------

/// A page being marked with a highlighter: the more of the file was read, the
/// more of its lines are highlighted.
class _SyllabusSheet extends StatelessWidget {
  final double progress;
  final double width;

  const _SyllabusSheet({required this.progress, required this.width});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, _) => CustomPaint(
        size: Size(width, width * 4 / 3),
        painter: _SyllabusSheetPainter(
          progress: value,
          pageColor: colors.surfaceColor,
          outlineColor: colors.inputBorderColor,
          lineColor: colors.textSecondary,
          highlightColor: colors.secondary,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _SyllabusSheetPainter extends CustomPainter {
  /// Line widths, as a fraction of the space between the margins.
  static const _lines = [0.55, 1.0, 0.8, 1.0, 0.65];

  final double progress;
  final Color pageColor;
  final Color outlineColor;
  final Color lineColor;
  final Color highlightColor;

  const _SyllabusSheetPainter({
    required this.progress,
    required this.pageColor,
    required this.outlineColor,
    required this.lineColor,
    required this.highlightColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 12;
    final fold = unit * 3.5;

    final page = Path()
      ..moveTo(unit, 0)
      ..lineTo(size.width - fold, 0)
      ..lineTo(size.width, fold)
      ..lineTo(size.width, size.height - unit)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - unit,
        size.height,
      )
      ..lineTo(unit, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - unit)
      ..lineTo(0, unit)
      ..quadraticBezierTo(0, 0, unit, 0)
      ..close();
    canvas.drawPath(page, Paint()..color = pageColor);
    canvas.drawPath(
      page,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final corner = Path()
      ..moveTo(size.width - fold, 0)
      ..lineTo(size.width - fold, fold)
      ..lineTo(size.width, fold)
      ..close();
    canvas.drawPath(corner, Paint()..color = outlineColor);

    final left = unit * 2;
    final maxWidth = size.width - left * 2;
    final top = fold + unit * 1.5;
    final spacing = (size.height - top - unit * 2) / (_lines.length - 1);

    for (final (index, fraction) in _lines.indexed) {
      final y = top + spacing * index;
      final end = left + maxWidth * fraction;
      final read = (progress * _lines.length - index).clamp(0.0, 1.0);

      if (read > 0) {
        canvas.drawLine(
          Offset(left, y),
          Offset(left + (end - left) * read, y),
          Paint()
            ..color = highlightColor
            ..strokeWidth = unit * 1.7,
        );
      }
      canvas.drawLine(
        Offset(left, y),
        Offset(end, y),
        Paint()
          ..color = lineColor
          ..strokeWidth = unit * 0.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_SyllabusSheetPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      pageColor != oldDelegate.pageColor ||
      outlineColor != oldDelegate.outlineColor ||
      lineColor != oldDelegate.lineColor ||
      highlightColor != oldDelegate.highlightColor;
}

// ---------------------------------------------------------------------------

class _DashedBorderPainter extends CustomPainter {
  static const _dash = 8.0;
  static const _gap = 6.0;
  static const _stroke = 1.5;

  final Color color;
  final double radius;

  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(_stroke / 2),
          Radius.circular(radius),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;

    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _gap) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
