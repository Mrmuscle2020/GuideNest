enum ManualNodeType { folder, tutorial }

class ManualNode {
  const ManualNode({
    required this.id,
    required this.parentId,
    required this.type,
    required this.title,
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? parentId;
  final ManualNodeType type;
  final String title;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isFolder => type == ManualNodeType.folder;
  bool get isTutorial => type == ManualNodeType.tutorial;

  ManualNode copyWith({
    String? id,
    String? parentId,
    ManualNodeType? type,
    String? title,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ManualNode(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      type: type ?? this.type,
      title: title ?? this.title,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

