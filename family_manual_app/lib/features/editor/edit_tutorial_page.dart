import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/manual_node.dart';
import '../../core/models/tutorial_block.dart';
import '../home/library_controller.dart';

class EditTutorialPage extends StatefulWidget {
  const EditTutorialPage({
    super.key,
    required this.parentId,
    this.tutorial,
  });

  final String parentId;
  final ManualNode? tutorial;

  @override
  State<EditTutorialPage> createState() => _EditTutorialPageState();
}

class _EditTutorialPageState extends State<EditTutorialPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late List<TutorialBlock> _blocks;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.tutorial?.title ?? '');
    final controller = context.read<LibraryController>();
    _blocks = widget.tutorial == null
        ? <TutorialBlock>[]
        : controller.blocksOf(widget.tutorial!.id);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<LibraryController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tutorial == null ? '新建教程' : '编辑教程'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: '教程标题'),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入教程标题';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('所属分类：${controller.pathLabelFor(widget.parentId)}'),
              const SizedBox(height: 16),
              Text(
                '内容步骤',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _blocks.isEmpty
                    ? const Center(
                        child: Text('还没有内容块，先添加文字或图片'),
                      )
                    : ListView.builder(
                        itemCount: _blocks.length,
                        itemBuilder: (BuildContext context, int index) {
                          final TutorialBlock block = _blocks[index];
                          return Card(
                            child: ListTile(
                              title: Text(
                                block.type == TutorialBlockType.text
                                    ? block.textContent
                                    : (block.imagePath.isEmpty
                                        ? '未设置图片路径'
                                        : block.imagePath),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                block.type == TutorialBlockType.text
                                    ? '文字步骤'
                                    : '图片步骤',
                              ),
                              leading: Icon(
                                block.type == TutorialBlockType.text
                                    ? Icons.notes
                                    : Icons.image_outlined,
                              ),
                              trailing: Wrap(
                                spacing: 4,
                                children: <Widget>[
                                  IconButton(
                                    onPressed: index == 0
                                        ? null
                                        : () => _moveBlock(index, index - 1),
                                    icon: const Icon(Icons.arrow_upward),
                                  ),
                                  IconButton(
                                    onPressed: index == _blocks.length - 1
                                        ? null
                                        : () => _moveBlock(index, index + 1),
                                    icon: const Icon(Icons.arrow_downward),
                                  ),
                                  IconButton(
                                    onPressed: () => _editBlock(index),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _blocks.removeAt(index);
                                      });
                                    },
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: _addTextBlock,
                    icon: const Icon(Icons.notes),
                    label: const Text('添加文字'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _addImageBlock,
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('添加图片'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    await controller.saveTutorial(
                      id: widget.tutorial?.id,
                      parentId: widget.parentId,
                      title: _titleController.text.trim(),
                      blocks: _blocks,
                    );

                    if (!mounted) {
                      return;
                    }
                    Navigator.of(context).pop();
                  },
                  child: const Text('保存教程'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addTextBlock() async {
    final String? text = await _promptText(
      title: '添加文字步骤',
      initialValue: '',
    );
    if (text == null || text.trim().isEmpty) {
      return;
    }

    setState(() {
      _blocks.add(
        TutorialBlock(
          id: '',
          tutorialId: widget.tutorial?.id ?? '',
          type: TutorialBlockType.text,
          textContent: text.trim(),
          imagePath: '',
          order: _blocks.length,
        ),
      );
    });
  }

  Future<void> _addImageBlock() async {
    final String? path = await _promptText(
      title: '添加图片路径',
      initialValue: '',
      hintText: '后续可替换为 image_picker 选图',
    );
    if (path == null || path.trim().isEmpty) {
      return;
    }

    setState(() {
      _blocks.add(
        TutorialBlock(
          id: '',
          tutorialId: widget.tutorial?.id ?? '',
          type: TutorialBlockType.image,
          textContent: '',
          imagePath: path.trim(),
          order: _blocks.length,
        ),
      );
    });
  }

  Future<void> _editBlock(int index) async {
    final TutorialBlock block = _blocks[index];
    final String? value = await _promptText(
      title: block.type == TutorialBlockType.text ? '编辑文字' : '编辑图片路径',
      initialValue: block.type == TutorialBlockType.text
          ? block.textContent
          : block.imagePath,
      hintText:
          block.type == TutorialBlockType.text ? null : '后续可替换为 image_picker 选图',
    );

    if (value == null || value.trim().isEmpty) {
      return;
    }

    setState(() {
      _blocks[index] = block.type == TutorialBlockType.text
          ? block.copyWith(textContent: value.trim())
          : block.copyWith(imagePath: value.trim());
    });
  }

  void _moveBlock(int oldIndex, int newIndex) {
    setState(() {
      final TutorialBlock item = _blocks.removeAt(oldIndex);
      _blocks.insert(newIndex, item);
    });
  }

  Future<String?> _promptText({
    required String title,
    required String initialValue,
    String? hintText,
  }) async {
    final TextEditingController controller =
        TextEditingController(text: initialValue);

    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            maxLines: 4,
            decoration: InputDecoration(hintText: hintText),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );

    controller.dispose();
    return result;
  }
}

