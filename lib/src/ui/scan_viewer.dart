import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album.dart';
import 'kit/button.dart';
import 'kit/theme.dart';

// The back cover and the booklet, one page at a time
class ScanViewer extends StatefulWidget {
  const ScanViewer({super.key, required this.album, required this.initial});

  final Album album;
  final String initial;

  @override
  State<ScanViewer> createState() => _ScanViewerState();
}

class _ScanViewerState extends State<ScanViewer> {
  late final _booklet = widget.album.booklet;
  late final _pages = [?widget.album.backPath, ..._booklet];
  late int _index = _pages.indexOf(widget.initial);

  void _turn(int step) =>
      setState(() => _index = (_index + step) % _pages.length);

  @override
  Widget build(BuildContext context) {
    final page = _pages[_index];
    final number = _booklet.indexOf(page) + 1;
    final caption = number == 0
        ? 'Back'
        : 'Booklet · $number / ${_booklet.length}';
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final narrow = AppSizes.isNarrow(context);
    final previous = AppIconButton(
      icon: LucideIcons.arrowLeft,
      label: 'Previous page',
      onPressed: () => _turn(-1),
    );
    final next = AppIconButton(
      icon: LucideIcons.arrowRight,
      label: 'Next page',
      onPressed: () => _turn(1),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(
            spacing: 12,
            children: [
              AppIconButton(
                icon: LucideIcons.x,
                label: 'Close',
                onPressed: () => Navigator.pop(context),
              ),
              Text(caption),
              if (narrow) ...[const Spacer(), previous, next],
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, AppSizes.overhang + 8),
            child: Row(
              spacing: 12,
              children: [
                if (!narrow) previous,
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SizedBox.expand(
                      // The scans are huge, only the visible size is decoded
                      child: Image(
                        image: ResizeImage(
                          FileImage(File(page)),
                          width: (constraints.maxWidth * ratio).round(),
                          height: (constraints.maxHeight * ratio).round(),
                          policy: .fit,
                        ),
                        semanticLabel: caption,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                ),
                if (!narrow) next,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
