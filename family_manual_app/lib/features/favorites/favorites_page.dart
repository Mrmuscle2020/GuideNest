import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/models/manual_node.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/node_list_tile.dart';
import '../home/library_controller.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LibraryController>(
      builder: (BuildContext context, LibraryController controller, _) {
        final favorites = controller.favorites;

        return Scaffold(
          appBar: AppBar(title: const Text('收藏')),
          body: favorites.isEmpty
              ? const EmptyState(message: '你还没有收藏教程')
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: favorites
                      .map(
                        (ManualNode node) => NodeListTile(
                          node: node,
                          subtitle: controller.pathLabelFor(node.parentId),
                          onTap: () {
                            Navigator.of(context).push(
                              AppRoutes.toTutorialDetail(node.id),
                            );
                          },
                        ),
                      )
                      .toList(),
                ),
        );
      },
    );
  }
}

