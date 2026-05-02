import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/models/manual_node.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/node_list_tile.dart';
import '../home/library_controller.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.standalone = false});

  final bool standalone;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LibraryController>(
      builder: (BuildContext context, LibraryController library, _) {
        final List<ManualNode> results = library.search(_query);
        final List<ManualNode> folders =
            results.where((ManualNode node) => node.isFolder).toList();
        final List<ManualNode> tutorials =
            results.where((ManualNode node) => node.isTutorial).toList();

        final page = SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: '输入关键词',
                  ),
                  onChanged: (String value) {
                    setState(() => _query = value);
                  },
                ),
              ),
              Expanded(
                child: _query.trim().isEmpty
                    ? const EmptyState(message: '输入关键词后开始搜索')
                    : results.isEmpty
                        ? const EmptyState(message: '没有找到相关内容')
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            children: <Widget>[
                              if (folders.isNotEmpty) ...<Widget>[
                                Text(
                                  '分类结果',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                ...folders.map(
                                  (ManualNode node) => NodeListTile(
                                    node: node,
                                    subtitle: library.pathLabelFor(node.parentId),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        AppRoutes.toCatalog(node),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (tutorials.isNotEmpty) ...<Widget>[
                                Text(
                                  '教程结果',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                ...tutorials.map(
                                  (ManualNode node) => NodeListTile(
                                    node: node,
                                    subtitle: library.pathLabelFor(node.parentId),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        AppRoutes.toTutorialDetail(node.id),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
              ),
            ],
          ),
        );

        if (!widget.standalone) {
          return Scaffold(
            appBar: AppBar(title: const Text('搜索')),
            body: page,
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('搜索')),
          body: page,
        );
      },
    );
  }
}

