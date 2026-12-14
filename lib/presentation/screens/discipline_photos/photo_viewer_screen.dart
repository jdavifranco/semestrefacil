import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/photos/models/photo.dart';
import '../../../generated/l10n.dart';
import 'discipline_photos_bloc.dart';
import 'discipline_photos_screen.dart';
import 'discipline_photos_state.dart';

/// One photo at a time, over the photos screen and with its bloc. Swiping goes
/// through the photos the filter lets through.
class PhotoViewerScreen extends StatefulWidget {
  /// The photo to open on.
  final String photoId;

  const PhotoViewerScreen({super.key, required this.photoId});

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final DisciplinePhotosBloc _bloc;
  late final PageController _pageController;
  late List<Photo> _photos;
  late int _index;
  var _isZoomed = false;
  var _fingerCount = 0;

  Photo get _photo => _photos[_index];

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<DisciplinePhotosBloc>(context);
    _photos = _bloc.state.visiblePhotos;
    _index = _photos.indexWhere((photo) => photo.id == widget.photoId);
    _pageController = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Stays on the same photo when a new date moves it, and goes to the next
  /// one when it is deleted.
  void _onPhotosChanged(BuildContext context, DisciplinePhotosState state) {
    final photos = state.visiblePhotos;
    if (photos.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final sameIndex = photos.indexWhere((photo) => photo.id == _photo.id);
    setState(() {
      _photos = photos;
      _index = sameIndex >= 0 ? sameIndex : _index.clamp(0, photos.length - 1);
      _isZoomed = false;
    });
    _pageController.jumpToPage(_index);
  }

  void _onFingersChanged(int change) {
    // A finger may still be down when the screen closes.
    if (!mounted) return;
    setState(() => _fingerCount += change);
  }

  Future<void> _changeDate() async {
    final photo = _photo;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = await showDatePicker(
      context: context,
      initialDate: photo.date,
      firstDate: DateTime(2000),
      // The phone's clock may have gone back since.
      lastDate: photo.date.isAfter(today) ? photo.date : today,
    );
    if (!mounted || date == null) return;
    await _bloc.changeDate(photo, date);
  }

  Future<void> _delete() async {
    final photo = _photo;
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _DeletePhotoDialog(),
    );
    if (!mounted || isConfirmed != true) return;
    await _bloc.delete(photo);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocListener<DisciplinePhotosBloc, DisciplinePhotosState>(
      listenWhen: (before, after) =>
          before.photos != after.photos || before.period != after.period,
      listener: _onPhotosChanged,
      // Black in both themes, so nothing competes with the photo.
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            photoDayLabel(context, _photo.date),
            style: context.typography.subtitle.copyWith(color: Colors.white),
          ),
        ),
        body: Listener(
          onPointerDown: (_) => _onFingersChanged(1),
          onPointerUp: (_) => _onFingersChanged(-1),
          onPointerCancel: (_) => _onFingersChanged(-1),
          child: PageView.builder(
            controller: _pageController,
            // While zoomed in, dragging moves the photo instead of the page. With
            // two fingers the page would win over the zoom, as it needs less
            // movement to start.
            physics: _isZoomed || _fingerCount > 1
                ? const NeverScrollableScrollPhysics()
                : null,
            onPageChanged: (index) => setState(() {
              _index = index;
              _isZoomed = false;
            }),
            itemCount: _photos.length,
            itemBuilder: (context, index) => _ZoomablePhoto(
              key: ValueKey(_photos[index].id),
              photo: _photos[index],
              label: s.photoLabel(
                index + 1,
                _photos.length,
                photoDayLabel(context, _photos[index].date),
              ),
              onZoomChanged: (isZoomed) => setState(() => _isZoomed = isZoomed),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceAround,
              overflowAlignment: OverflowBarAlignment.center,
              children: [
                _ViewerAction(
                  icon: Icons.edit_calendar_rounded,
                  label: s.photoChangeDate,
                  onPressed: _changeDate,
                ),
                _ViewerAction(
                  icon: Icons.delete_outline_rounded,
                  label: s.photoDelete,
                  onPressed: _delete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _ViewerAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _ViewerAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: Colors.white),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

// ---------------------------------------------------------------------------

class _ZoomablePhoto extends StatefulWidget {
  final Photo photo;
  final String label;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomablePhoto({
    super.key,
    required this.photo,
    required this.label,
    required this.onZoomChanged,
  });

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _controller = TransformationController();
  var _isZoomed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _checkZoom() {
    final isZoomed = _controller.value.getMaxScaleOnAxis() > 1.01;
    if (isZoomed == _isZoomed) return;
    setState(() => _isZoomed = isZoomed);
    widget.onZoomChanged(isZoomed);
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _controller,
      maxScale: 5,
      // At its full size, a drag is for the page.
      panEnabled: _isZoomed,
      onInteractionUpdate: (_) => _checkZoom(),
      onInteractionEnd: (_) => _checkZoom(),
      child: SizedBox.expand(
        child: Image.file(
          File(widget.photo.path),
          fit: BoxFit.contain,
          semanticLabel: widget.label,
          errorBuilder: (_, _, _) => const _MissingPhoto(),
        ),
      ),
    );
  }
}

/// The file is gone, as after restoring a backup, which leaves photos out.
class _MissingPhoto extends StatelessWidget {
  const _MissingPhoto();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          S.of(context).photoMissing,
          textAlign: TextAlign.center,
          style: context.typography.body.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _DeletePhotoDialog extends StatelessWidget {
  const _DeletePhotoDialog();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;

    return AlertDialog(
      scrollable: true,
      title: Text(s.photoDeleteTitle, style: typography.title),
      content: Text(
        s.photoDeleteMessage,
        style: typography.body.copyWith(color: colors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(s.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: colors.error),
          child: Text(s.photoDelete),
        ),
      ],
    );
  }
}
