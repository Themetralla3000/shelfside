import 'package:material_ui/material_ui.dart';

import '../service/queue-service.dart';
import 'reorderable_track_list.dart';

class QueueView extends StatelessWidget {
  const QueueView({super.key});

  @override
  Widget build(BuildContext context) {
    final queue = QueueService.instance;
    return Column(
      children: [
        ListTile(
          title: const Text('Queue'),
          trailing: TextButton(
            onPressed: queue.clearUpcoming,
            child: const Text('Clear upcoming'),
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
    );
  }
}
