import 'package:flutter/material.dart';

import '../../core/models/manual_node.dart';

class NodeListTile extends StatelessWidget {
  const NodeListTile({
    super.key,
    required this.node,
    required this.onTap,
    this.onLongPress,
    this.subtitle,
  });

  final ManualNode node;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        leading: Icon(
          node.isFolder ? Icons.folder_outlined : Icons.description_outlined,
        ),
        title: Text(node.title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: node.isTutorial && node.isFavorite
            ? const Icon(Icons.star, color: Colors.amber)
            : null,
      ),
    );
  }
}
