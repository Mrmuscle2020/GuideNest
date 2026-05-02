import 'package:flutter/material.dart';

import '../../core/models/manual_node.dart';
import '../../core/models/tutorial_block.dart';
import '../../core/repositories/manual_repository.dart';

class LibraryController extends ChangeNotifier {
  LibraryController({required this.repository});

  final ManualRepository repository;
  bool isReady = false;

  Future<void> initialize() async {
    await repository.initialize();
    isReady = true;
    notifyListeners();
  }

  List<ManualNode> get topLevelNodes =>
      isReady ? repository.getTopLevelNodes() : const <ManualNode>[];

  List<ManualNode> get favorites =>
      isReady ? repository.getFavoriteTutorials() : const <ManualNode>[];

  List<ManualNode> get recentTutorials =>
      isReady ? repository.getRecentTutorials() : const <ManualNode>[];

  List<ManualNode> childrenOf(String? parentId) =>
      isReady ? repository.getChildren(parentId) : const <ManualNode>[];

  List<TutorialBlock> blocksOf(String tutorialId) =>
      isReady ? repository.getTutorialBlocks(tutorialId) : const <TutorialBlock>[];

  List<ManualNode> search(String query) =>
      isReady ? repository.searchNodes(query) : const <ManualNode>[];

  ManualNode? nodeById(String id) => isReady ? repository.getNode(id) : null;

  List<ManualNode> breadcrumbsFor(String id) =>
      isReady ? repository.getBreadcrumbs(id) : const <ManualNode>[];

  String pathLabelFor(String? nodeId) {
    if (nodeId == null) {
      return '首页';
    }
    final breadcrumbs = breadcrumbsFor(nodeId);
    return breadcrumbs.map((ManualNode item) => item.title).join(' / ');
  }

  Future<void> markTutorialViewed(String tutorialId) async {
    await repository.markTutorialViewed(tutorialId);
    notifyListeners();
  }

  Future<void> toggleFavorite(String tutorialId) async {
    await repository.toggleFavorite(tutorialId);
    notifyListeners();
  }

  Future<ManualNode> saveFolder({
    String? id,
    required String? parentId,
    required String title,
  }) async {
    final ManualNode node = await repository.saveFolder(
      id: id,
      parentId: parentId,
      title: title,
    );
    notifyListeners();
    return node;
  }

  Future<ManualNode> saveTutorial({
    String? id,
    required String parentId,
    required String title,
    required List<TutorialBlock> blocks,
  }) async {
    final ManualNode node = await repository.saveTutorial(
      id: id,
      parentId: parentId,
      title: title,
      blocks: blocks,
    );
    notifyListeners();
    return node;
  }

  Future<void> deleteNode(String id) async {
    await repository.deleteNode(id);
    notifyListeners();
  }
}

