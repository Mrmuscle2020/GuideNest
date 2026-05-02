import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/models/manual_node.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/node_list_tile.dart';
import '../home/library_controller.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key, required this.folderId});

  final String folderId;

  @override
  Widget build(BuildContext context) {
    return Consumer<LibraryController>(
      builder: (BuildContext context, LibraryController controller, _) {
        final ManualNode? folder = controller.nodeById(folderId);
        final List<ManualNode> children = controller.childrenOf(folderId);
        final String breadcrumb = controller
            .breadcrumbsFor(folderId)
            .map((ManualNode node) => node.title)
            .join(' / ');

        if (folder == null) {
          return const Scaffold(
            body: Center(child: Text('分类不存在')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(folder.title),
            actions: <Widget>[
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(AppRoutes.toSearchPage());
                },
                icon: const Icon(Icons.search),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Text(
                breadcrumb,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              if (children.isEmpty)
                const EmptyState(message: '这个分类里还没有内容')
              else
                ...children.map(
                  (ManualNode node) => NodeListTile(
                    node: node,
                    onTap: () async {
                      if (node.isFolder) {
                        await Navigator.of(context).push(
                          AppRoutes.toCatalog(node),
                        );
                      } else {
                        await Navigator.of(context).push(
                          AppRoutes.toTutorialDetail(node.id),
                        );
                      }
                    },
                    onLongPress: () => _showActions(context, controller, node),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showCreateSheet(context, folder),
            icon: const Icon(Icons.add),
            label: const Text('新建'),
          ),
        );
      },
    );
  }

  Future<void> _showCreateSheet(BuildContext context, ManualNode folder) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.create_new_folder_outlined),
                title: const Text('新建分类'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    AppRoutes.toEditFolder(parentId: folder.id),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('新建教程'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    AppRoutes.toEditTutorial(parentId: folder.id),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showActions(
    BuildContext context,
    LibraryController controller,
    ManualNode node,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (node.isFolder)
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('重命名分类'),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      AppRoutes.toEditFolder(
                        parentId: node.parentId,
                        folder: node,
                      ),
                    );
                  },
                ),
              if (node.isTutorial)
                ListTile(
                  leading: const Icon(Icons.edit_note_outlined),
                  title: const Text('编辑教程'),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      AppRoutes.toEditTutorial(
                        parentId: node.parentId!,
                        tutorial: node,
                      ),
                    );
                  },
                ),
              if (node.isTutorial)
                ListTile(
                  leading: Icon(
                    node.isFavorite ? Icons.star : Icons.star_border,
                  ),
                  title: Text(node.isFavorite ? '取消收藏' : '加入收藏'),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await controller.toggleFavorite(node.id);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('删除'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final bool? confirmed = await showDialog<bool>(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('确认删除'),
                        content: Text('确定删除“${node.title}”吗？'),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('取消'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('删除'),
                          ),
                        ],
                      );
                    },
                  );

                  if (confirmed != true || !context.mounted) {
                    return;
                  }

                  try {
                    await controller.deleteNode(node.id);
                  } on StateError catch (error) {
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error.message.toString())),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
