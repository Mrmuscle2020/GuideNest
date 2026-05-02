# family_manual_app

这是一个给“家庭电子说明书”项目准备的 Flutter 代码骨架。

当前状态：

- 已有基础页面结构
- 已有目录树和教程块的数据模型
- 已有首页、目录、收藏、搜索、教程详情、编辑页
- 当前使用内存假数据，方便先跑原型
- 还没有接入 SQLite、图片选择和真机平台工程

## 当前限制

这个目录里还没有通过 `flutter create` 生成的 Android 和 iOS 平台工程，因为当前环境没有检测到 Flutter SDK。

后续在本机装好 Flutter 后，进入本目录执行：

```bash
flutter create .
flutter pub get
flutter run
```

建议后续开发顺序：

1. 先运行当前假数据版本，确认页面结构
2. 把内存仓库替换为 SQLite 仓库
3. 接入 `image_picker` 和本地图片复制逻辑
4. 增加删除确认、排序、最近查看等功能

