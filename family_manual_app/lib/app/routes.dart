import 'package:flutter/material.dart';

import '../core/models/manual_node.dart';
import '../features/catalog/catalog_page.dart';
import '../features/editor/edit_folder_page.dart';
import '../features/editor/edit_tutorial_page.dart';
import '../features/search/search_page.dart';
import '../features/tutorial/tutorial_detail_page.dart';

class AppRoutes {
  static Route<void> toCatalog(ManualNode folder) {
    return MaterialPageRoute<void>(
      builder: (_) => CatalogPage(folderId: folder.id),
    );
  }

  static Route<void> toTutorialDetail(String tutorialId) {
    return MaterialPageRoute<void>(
      builder: (_) => TutorialDetailPage(tutorialId: tutorialId),
    );
  }

  static Route<void> toEditFolder({
    required String? parentId,
    ManualNode? folder,
  }) {
    return MaterialPageRoute<void>(
      builder: (_) => EditFolderPage(parentId: parentId, folder: folder),
    );
  }

  static Route<void> toEditTutorial({
    required String parentId,
    ManualNode? tutorial,
  }) {
    return MaterialPageRoute<void>(
      builder: (_) => EditTutorialPage(parentId: parentId, tutorial: tutorial),
    );
  }

  static Route<void> toSearchPage() {
    return MaterialPageRoute<void>(
      builder: (_) => const SearchPage(standalone: true),
    );
  }
}

