import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/manual_node.dart';
import '../home/library_controller.dart';

class EditFolderPage extends StatefulWidget {
  const EditFolderPage({
    super.key,
    required this.parentId,
    this.folder,
  });

  final String? parentId;
  final ManualNode? folder;

  @override
  State<EditFolderPage> createState() => _EditFolderPageState();
}

class _EditFolderPageState extends State<EditFolderPage> {
  late final TextEditingController _titleController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.folder?.title ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<LibraryController>();
    final parentLabel = controller.pathLabelFor(widget.parentId);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.folder == null ? '新建分类' : '编辑分类'),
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
                decoration: const InputDecoration(labelText: '分类名称'),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入分类名称';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('所属位置：$parentLabel'),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    await controller.saveFolder(
                      id: widget.folder?.id,
                      parentId: widget.parentId,
                      title: _titleController.text.trim(),
                    );

                    if (!mounted) {
                      return;
                    }
                    Navigator.of(context).pop();
                  },
                  child: const Text('保存'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

