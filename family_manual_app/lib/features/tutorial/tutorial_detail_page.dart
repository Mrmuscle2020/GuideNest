import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/models/manual_node.dart';
import '../../core/models/tutorial_block.dart';
import '../home/library_controller.dart';

class TutorialDetailPage extends StatefulWidget {
  const TutorialDetailPage({super.key, required this.tutorialId});

  final String tutorialId;

  @override
  State<TutorialDetailPage> createState() => _TutorialDetailPageState();
}

class _TutorialDetailPageState extends State<TutorialDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LibraryController>().markTutorialViewed(widget.tutorialId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LibraryController>(
      builder: (BuildContext context, LibraryController controller, _) {
        final ManualNode? tutorial = controller.nodeById(widget.tutorialId);
        if (tutorial == null) {
          return const Scaffold(
            body: Center(child: Text('教程不存在')),
          );
        }

        final List<TutorialBlock> blocks = controller.blocksOf(widget.tutorialId);
        final String path = controller
            .breadcrumbsFor(widget.tutorialId)
            .map((ManualNode node) => node.title)
            .join(' / ');

        return Scaffold(
          appBar: AppBar(title: Text(tutorial.title)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: <Widget>[
              Text(
                path,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              if (blocks.isEmpty)
                const Text('这个教程还没有内容')
              else
                ...blocks.asMap().entries.map((entry) {
                  final index = entry.key;
                  final TutorialBlock block = entry.value;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '步骤 ${index + 1}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          if (block.type == TutorialBlockType.text)
                            Text(
                              block.textContent,
                              style: Theme.of(context).textTheme.bodyLarge,
                            )
                          else
                            _ImageBlock(path: block.imagePath),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
          bottomSheet: SafeArea(
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await controller.toggleFavorite(tutorial.id);
                      },
                      icon: Icon(
                        tutorial.isFavorite ? Icons.star : Icons.star_border,
                      ),
                      label: Text(tutorial.isFavorite ? '已收藏' : '收藏'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          AppRoutes.toEditTutorial(
                            parentId: tutorial.parentId!,
                            tutorial: tutorial,
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('编辑'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ImageBlock extends StatelessWidget {
  const _ImageBlock({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) {
      return const _ImagePlaceholder(label: '图片路径为空');
    }

    final file = File(path);
    if (!file.existsSync()) {
      return _ImagePlaceholder(label: '找不到图片：$path');
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(file, fit: BoxFit.cover),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE7DA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          const Icon(Icons.image_not_supported_outlined, size: 36),
          const SizedBox(height: 8),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

