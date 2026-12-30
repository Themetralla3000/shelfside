import 'package:flutter/widgets.dart';

import '../service/queue-service.dart';
import 'reorderable_track_list.dart';
import 'kit/button.dart';
import 'kit/theme.dart';

class QueueView extends StatelessWidget {
  const QueueView({super.key});

  @override
  Widget build(BuildContext context) {
    final queue = QueueService.instance;
    return ColoredBox(
      color: AppColors.of(context).surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Expanded(child: Text('Queue', style: AppText.heading)),
                AppButton(
                  label: 'Clear upcoming',
                  onPressed: queue.clearUpcoming,
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: queue.changes,
              initialData: queue.current,
              builder: (context, snapshot) {
                final (tracks, index) = snapshot.data!;
                return ReorderableTrackList(
                  tracks: tracks,
                  current: index,
                  onTap: queue.jump,
                  onMove: queue.move,
                  onRemove: queue.remove,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
