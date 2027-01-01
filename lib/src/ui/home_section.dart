import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'kit/button.dart';
import 'kit/theme.dart';
import 'tile_grid.dart';

// A titled grid that shows only the first tiles until it's expanded
class HomeSection extends StatefulWidget {
  const HomeSection({
    super.key,
    required this.title,
    required this.tiles,
    this.lastTile,
    this.action,
  });

  final String title;
  final List<Widget> tiles;
  final Widget? lastTile; // Always visible, and not counted
  final Widget? action;

  @override
  State<HomeSection> createState() => _HomeSectionState();
}

class _HomeSectionState extends State<HomeSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final tiles = widget.tiles, last = widget.lastTile;
        final columns = TileGrid.columnsFor(constraints.crossAxisExtent);
        // A single row would be too short on a phone
        final rows = columns < 4 ? 2 : 1;
        final fitting = rows * columns - (last == null ? 0 : 1);
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                height: 44,
                padding: const EdgeInsets.only(left: 24, right: 12),
                child: Row(
                  children: [
                    Text(widget.title, style: AppText.heading),
                    const SizedBox(width: 10),
                    Text(
                      '${tiles.length}',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const Spacer(),
                    ?widget.action,
                    if (tiles.length > fitting)
                      AppButton(
                        icon: _expanded
                            ? LucideIcons.chevronUp
                            : LucideIcons.chevronDown,
                        label: _expanded ? 'Show less' : 'Show all',
                        onPressed: () => setState(() => _expanded = !_expanded),
                      ),
                  ],
                ),
              ),
            ),
            TileGrid(
              tiles: [...(_expanded ? tiles : tiles.take(fitting)), ?last],
            ),
          ],
        );
      },
    );
  }
}
