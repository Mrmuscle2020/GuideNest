enum TutorialBlockType { text, image }

class TutorialBlock {
  const TutorialBlock({
    required this.id,
    required this.tutorialId,
    required this.type,
    required this.textContent,
    required this.imagePath,
    required this.order,
  });

  final String id;
  final String tutorialId;
  final TutorialBlockType type;
  final String textContent;
  final String imagePath;
  final int order;

  TutorialBlock copyWith({
    String? id,
    String? tutorialId,
    TutorialBlockType? type,
    String? textContent,
    String? imagePath,
    int? order,
  }) {
    return TutorialBlock(
      id: id ?? this.id,
      tutorialId: tutorialId ?? this.tutorialId,
      type: type ?? this.type,
      textContent: textContent ?? this.textContent,
      imagePath: imagePath ?? this.imagePath,
      order: order ?? this.order,
    );
  }
}

