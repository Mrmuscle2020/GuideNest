import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/models/manual_node.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/node_list_tile.dart';
import '../editor/edit_folder_page.dart';
import 'library_controller.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onOpenSearch});

  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    return Consumer<LibraryController>(
      builder: (BuildContext context, LibraryController controller, _) {
        if (!controller.isReady) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final List<ManualNode> topLevelNodes = controller.topLevelNodes;
        final List<ManualNode> favorites = controller.favorites;
        final List<ManualNode> recentTutorials = controller.recentTutorials;

        return Scaffold(
          appBar: AppBar(title: const Text('电子说明书')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              InkWell(
                onTap: onOpenSearch,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: '搜索教程或分类',
                  ),
                  child: const SizedBox(height: 8),
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: '常用教程',
                child: favorites.isEmpty
                    ? const EmptyState(message: '还没有收藏教程')
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: favorites
                            .take(6)
                            .map(
                              (ManualNode node) => ActionChip(
                                label: Text(node.title),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    AppRoutes.toTutorialDetail(node.id),
                                  );
                                },
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 12),
              _Section(
                title: '最近查看',
                child: recentTutorials.isEmpty
                    ? const EmptyState(message: '还没有最近查看')
                    : Column(
                        children: recentTutorials
                            .map(
                              (ManualNode node) => NodeListTile(
                                node: node,
                                subtitle:
                                    controller.pathLabelFor(node.parentId),
                                onTap: () {
                                  Navigator.of(context).push(
                                    AppRoutes.toTutorialDetail(node.id),
                                  );
                                },
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 12),
              _Section(
                title: '顶层分类',
                child: topLevelNodes.isEmpty
                    ? const EmptyState(message: '还没有分类，先建一个吧')
                    : Column(
                        children: topLevelNodes
                            .map(
                              (ManualNode node) => NodeListTile(
                                node: node,
                                onTap: () {
                                  Navigator.of(context).push(
                                    AppRoutes.toCatalog(node),
                                  );
                                },
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EditFolderPage(parentId: null),
                ),
              );
            },
            icon: const Icon(Icons.create_new_folder_outlined),
            label: const Text('新建分类'),
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

