import '../models/manual_node.dart';
import '../models/tutorial_block.dart';

abstract class ManualRepository {
  Future<void> initialize();

  List<ManualNode> getTopLevelNodes();

  List<ManualNode> getChildren(String? parentId);

  List<ManualNode> getFavoriteTutorials();

  List<ManualNode> getRecentTutorials();

  List<ManualNode> searchNodes(String query);

  List<TutorialBlock> getTutorialBlocks(String tutorialId);

  ManualNode? getNode(String id);

  List<ManualNode> getBreadcrumbs(String id);

  Future<ManualNode> saveFolder({
    String? id,
    required String? parentId,
    required String title,
  });

  Future<ManualNode> saveTutorial({
    String? id,
    required String parentId,
    required String title,
    required List<TutorialBlock> blocks,
  });

  Future<void> toggleFavorite(String tutorialId);

  Future<void> markTutorialViewed(String tutorialId);

  Future<void> deleteNode(String id);
}

