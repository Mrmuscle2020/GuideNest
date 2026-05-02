import '../models/manual_node.dart';
import '../models/tutorial_block.dart';
import 'manual_repository.dart';

class InMemoryManualRepository implements ManualRepository {
  final List<ManualNode> _nodes = <ManualNode>[];
  final List<TutorialBlock> _blocks = <TutorialBlock>[];
  final List<String> _recentTutorialIds = <String>[];
  int _idCounter = 0;
  bool _initialized = false;

  String _newId(String prefix) {
    _idCounter += 1;
    return '${prefix}_$_idCounter';
  }

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    final now = DateTime.now();

    const phoneId = 'folder_phone';
    const appliancesId = 'folder_appliances';
    const medicineId = 'folder_medicine';
    const dailyId = 'folder_phone_daily';
    const appsId = 'folder_phone_apps';
    const wechatId = 'folder_wechat';
    const dishwasherId = 'folder_dishwasher';
    const robotId = 'folder_robot';
    const videoCallId = 'tutorial_wechat_video_call';
    const rechargeId = 'tutorial_recharge';
    const robotReturnId = 'tutorial_robot_return';

    _nodes.addAll(<ManualNode>[
      ManualNode(
        id: phoneId,
        parentId: null,
        type: ManualNodeType.folder,
        title: '手机',
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: appliancesId,
        parentId: null,
        type: ManualNodeType.folder,
        title: '家电',
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: medicineId,
        parentId: null,
        type: ManualNodeType.folder,
        title: '药物',
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: dailyId,
        parentId: phoneId,
        type: ManualNodeType.folder,
        title: '日常功能',
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: appsId,
        parentId: phoneId,
        type: ManualNodeType.folder,
        title: 'App 操作',
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: wechatId,
        parentId: appsId,
        type: ManualNodeType.folder,
        title: '微信',
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: dishwasherId,
        parentId: appliancesId,
        type: ManualNodeType.folder,
        title: '洗碗机',
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: robotId,
        parentId: appliancesId,
        type: ManualNodeType.folder,
        title: '扫地机器人',
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: videoCallId,
        parentId: wechatId,
        type: ManualNodeType.tutorial,
        title: '微信视频聊天',
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: rechargeId,
        parentId: dailyId,
        type: ManualNodeType.tutorial,
        title: '手机充话费',
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      ),
      ManualNode(
        id: robotReturnId,
        parentId: robotId,
        type: ManualNodeType.tutorial,
        title: '扫地机器人回充',
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    _blocks.addAll(<TutorialBlock>[
      const TutorialBlock(
        id: 'block_1',
        tutorialId: videoCallId,
        type: TutorialBlockType.text,
        textContent: '打开微信，进入聊天列表。',
        imagePath: '',
        order: 0,
      ),
      const TutorialBlock(
        id: 'block_2',
        tutorialId: videoCallId,
        type: TutorialBlockType.text,
        textContent: '点开需要联系的人，点击右下角加号，再选择视频通话。',
        imagePath: '',
        order: 1,
      ),
      const TutorialBlock(
        id: 'block_3',
        tutorialId: rechargeId,
        type: TutorialBlockType.text,
        textContent: '打开运营商 App 或微信生活缴费入口。',
        imagePath: '',
        order: 0,
      ),
      const TutorialBlock(
        id: 'block_4',
        tutorialId: rechargeId,
        type: TutorialBlockType.text,
        textContent: '输入手机号，确认金额后支付。',
        imagePath: '',
        order: 1,
      ),
      const TutorialBlock(
        id: 'block_5',
        tutorialId: robotReturnId,
        type: TutorialBlockType.text,
        textContent: '确认充电座已通电，再按下机器顶部回充按钮。',
        imagePath: '',
        order: 0,
      ),
    ]);

    _recentTutorialIds
      ..clear()
      ..addAll(<String>[videoCallId, rechargeId]);

    _initialized = true;
  }

  @override
  List<ManualNode> getTopLevelNodes() => getChildren(null);

  @override
  List<ManualNode> getChildren(String? parentId) {
    final children = _nodes
        .where((ManualNode node) => node.parentId == parentId)
        .toList()
      ..sort((ManualNode a, ManualNode b) {
        if (a.type != b.type) {
          return a.isFolder ? -1 : 1;
        }
        return a.title.compareTo(b.title);
      });
    return children;
  }

  @override
  List<ManualNode> getFavoriteTutorials() {
    return _nodes
        .where((ManualNode node) => node.isTutorial && node.isFavorite)
        .toList()
      ..sort((ManualNode a, ManualNode b) => a.title.compareTo(b.title));
  }

  @override
  List<ManualNode> getRecentTutorials() {
    final Map<String, ManualNode> byId = <String, ManualNode>{
      for (final ManualNode node in _nodes) node.id: node,
    };
    return _recentTutorialIds
        .map((String id) => byId[id])
        .whereType<ManualNode>()
        .toList();
  }

  @override
  List<ManualNode> searchNodes(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return const <ManualNode>[];
    }

    return _nodes.where((ManualNode node) {
      return node.title.toLowerCase().contains(trimmed);
    }).toList()
      ..sort((ManualNode a, ManualNode b) {
        if (a.type != b.type) {
          return a.isFolder ? -1 : 1;
        }
        return a.title.compareTo(b.title);
      });
  }

  @override
  List<TutorialBlock> getTutorialBlocks(String tutorialId) {
    return _blocks
        .where((TutorialBlock block) => block.tutorialId == tutorialId)
        .toList()
      ..sort((TutorialBlock a, TutorialBlock b) => a.order.compareTo(b.order));
  }

  @override
  ManualNode? getNode(String id) {
    for (final ManualNode node in _nodes) {
      if (node.id == id) {
        return node;
      }
    }
    return null;
  }

  @override
  List<ManualNode> getBreadcrumbs(String id) {
    final List<ManualNode> result = <ManualNode>[];
    ManualNode? current = getNode(id);
    while (current != null) {
      result.insert(0, current);
      current = current.parentId == null ? null : getNode(current.parentId!);
    }
    return result;
  }

  @override
  Future<ManualNode> saveFolder({
    String? id,
    required String? parentId,
    required String title,
  }) async {
    final now = DateTime.now();
    if (id == null) {
      final ManualNode created = ManualNode(
        id: _newId('folder'),
        parentId: parentId,
        type: ManualNodeType.folder,
        title: title,
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      );
      _nodes.add(created);
      return created;
    }

    final int index = _nodes.indexWhere((ManualNode node) => node.id == id);
    final ManualNode updated = _nodes[index].copyWith(
      title: title,
      updatedAt: now,
    );
    _nodes[index] = updated;
    return updated;
  }

  @override
  Future<ManualNode> saveTutorial({
    String? id,
    required String parentId,
    required String title,
    required List<TutorialBlock> blocks,
  }) async {
    final now = DateTime.now();
    late final ManualNode savedNode;

    if (id == null) {
      savedNode = ManualNode(
        id: _newId('tutorial'),
        parentId: parentId,
        type: ManualNodeType.tutorial,
        title: title,
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      );
      _nodes.add(savedNode);
    } else {
      final int index = _nodes.indexWhere((ManualNode node) => node.id == id);
      savedNode = _nodes[index].copyWith(title: title, updatedAt: now);
      _nodes[index] = savedNode;
      _blocks.removeWhere((TutorialBlock block) => block.tutorialId == id);
    }

    for (int i = 0; i < blocks.length; i += 1) {
      final TutorialBlock block = blocks[i];
      _blocks.add(
        block.copyWith(
          id: block.id.isEmpty ? _newId('block') : block.id,
          tutorialId: savedNode.id,
          order: i,
        ),
      );
    }

    return savedNode;
  }

  @override
  Future<void> toggleFavorite(String tutorialId) async {
    final int index =
        _nodes.indexWhere((ManualNode node) => node.id == tutorialId);
    if (index == -1) {
      return;
    }

    final ManualNode node = _nodes[index];
    _nodes[index] = node.copyWith(
      isFavorite: !node.isFavorite,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> markTutorialViewed(String tutorialId) async {
    _recentTutorialIds.remove(tutorialId);
    _recentTutorialIds.insert(0, tutorialId);
    if (_recentTutorialIds.length > 8) {
      _recentTutorialIds.removeLast();
    }
  }

  @override
  Future<void> deleteNode(String id) async {
    final ManualNode? node = getNode(id);
    if (node == null) {
      return;
    }

    if (node.isFolder) {
      final bool hasChildren =
          _nodes.any((ManualNode child) => child.parentId == id);
      if (hasChildren) {
        throw StateError('请先删除该分类下的内容。');
      }
    }

    _nodes.removeWhere((ManualNode item) => item.id == id);
    _blocks.removeWhere((TutorialBlock block) => block.tutorialId == id);
    _recentTutorialIds.remove(id);
  }
}

