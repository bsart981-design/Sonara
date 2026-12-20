import 'package:flutter/material.dart';

import '../core/helpers.dart';
import '../services/player_service.dart';
import 'cover_art.dart';

void showQueueSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (ctx, controller) => ListenableBuilder(
        listenable: PlayerService.instance,
        builder: (ctx, _) {
          final svc = PlayerService.instance;
          final current = svc.player.currentIndex;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Text(
                      'Up next (${svc.queue.length})',
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Text('Hold & drag to reorder',
                        style: Theme.of(ctx).textTheme.bodySmall),
                  ],
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  scrollController: controller,
                  itemCount: svc.queue.length,
                  onReorder: (oldI, newI) {
                    if (newI > oldI) newI -= 1;
                    svc.moveInQueue(oldI, newI);
                  },
                  itemBuilder: (c, i) {
                    final s = svc.queue[i];
                    return ListTile(
                      key: ValueKey('q$i-${s.id}'),
                      selected: i == current,
                      leading: CoverArt(id: s.id, size: 46),
                      title: Text(s.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(artistName(s.artist),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () => svc.player.seek(Duration.zero, index: i),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => svc.removeFromQueue(i),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
