import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'kit/theme.dart';

// The cover of an album, or a plain one with its name if there is none
class Cover extends StatelessWidget {
  const Cover({
    super.key,
    required this.image,
    required this.title,
    required this.artist,
  });

  Cover.file(
    String? path, {
    super.key,
    int? cacheWidth,
    required this.title,
    required this.artist,
  }) : image = path == null
           ? null
           : ResizeImage.resizeIfNeeded(
               cacheWidth,
               null,
               FileImage(File(path)),
             );

  final ImageProvider? image;
  final String title, artist;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    if (image != null) {
      return Image(image: image, fit: .cover, gaplessPlayback: true);
    }
    return ColoredBox(
      color: AppColors.highlight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth;
          if (side < 100) return Icon(LucideIcons.disc3, size: side / 2);
          return Padding(
            padding: EdgeInsets.all(side * 0.08),
            child: Column(
              crossAxisAlignment: .start,
              mainAxisAlignment: .spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 4,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontSize: side * 0.11,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  artist,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: TextStyle(
                    fontSize: side * 0.065,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
