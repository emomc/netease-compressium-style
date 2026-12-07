# Compressium Style 网易附加包

这是基于 Compressium 公开功能说明的独立 Bedrock/网易附加包实现，不包含原模组 Java 源码；资源包中包含 1 到 9 级覆盖层纹理，用于本地迁移测试。当前覆盖层为项目内重绘版本；如公开发布，请确认相关素材的再分发授权。

工程源目录固定为 `behavior_pack/` 与 `resource_pack/`，供 MCStudio 自动打包和代码审核读取；不要改回带随机后缀的目录名，也不要把 `dist/` 或审核暂存目录作为上传根目录。

- 支持材料（20 种）：石头、圆石、深板岩、深板岩圆石、砂砾、沙子、泥土、黏土块、煤炭块、铜块、铁块、金块、青金石块、红石块、钻石块、绿宝石块、下界合金块、下界岩、石英块、末地石
- 每种材料支持 1-9 级压缩块
- 3x3 压缩配方；单个压缩块可反向解压为 9 个上一级材料
- 网易自定义 Compressium 标签页
- 石材、土质、矿物、下界、末地五个分类分组，用于物品栏中的按类折叠/展开
- MCStudio 自动代码审核直接读取工程根目录的 `behavior_pack/` 与 `resource_pack/`；脚本生成的审核 ZIP 位于工程外的同级 `_artifacts/` 目录，`.mcaddon` 仅用于游戏导入
- 为兼容网易客户端世界渲染，底图与 layer_1.png 到 layer_9.png 已预合成为不透明方块纹理；这些是方块外观，不是背包角标
- 网易物品栏等级角标使用独立的 textures/ui/compressium/badge_1.png 到 badge_9.png，通过 SetItemLayer 叠加到物品图标，不修改方块底图
- 角标只写入玩家 INVENTORY 槽位；不会主动写入 CARRIED 或 OFFHAND，手持三维模型、掉落物和世界放置方块不使用该角标层
- 角标脚本监听 PlayerInventoryOpenScriptServerEvent 与 InventoryItemChangedServerEvent，按 compressium_<材料>_<等级> 自动匹配 1-9 级图层

目标版本：MC Studio 1.1.48 / 游戏资源格式 1.21.40；当前附加包版本：1.0.9。
