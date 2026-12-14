# 小满 · v0.3.0 剧情角色与写实站姿建模稿

## v0.3 归档

现行工程使用 [Xiaoman06.glb](../../assets/actors/Xiaoman06.glb)。[生成脚本](../v06/actors.py)取用下述绑定源文件。以下记录保留用于追溯旧版，不会随游戏发行。

旧版默认使用 ../../assets/archive/Xiaoman_Actor.glb。Xiaoman_Actor.blend 为绑定源文件。Tripo 双足 Mixamo 任务 01a2749a-baf3-7c3c-8c00-c2a61337da98，绑定模型 01a2749e-7797-79f6-89f8-a8e712c6568d。Xiaoman_Rig_Tripo.glb 是原始导出，Rig_Decoded.glb 是本地解码副本。用 Blender 4.5 后台运行 build_actor.py 会覆盖旧版绑定源文件和归档 GLB。

身体 95,999 个三角面，眼部曲面另有 2,560 个三角面。骨骼姿势和双臂求解见 scripts/actors/xiaoman_rig.gd。眼睛表面在 Blender 中以透明占位，进入 Godot 后加载动态材质。口型与眨眼为简化形变，头发和衣物仍与身体共用网格。坐立使用剧情转场。下文为更早的静态建模稿制作记录。

## 独立静态预览

2026-12-14。独立美术评审版本。项目根目录的 Preview-Static.cmd 进入 Godot 模型预览。左键横拖旋转，右键平移，滚轮以光标为中心缩放。1、2、3 切换正面、左侧、背面，F 看脸，R 复位，Esc 退出。

## 交付

- studio.png 与 detail.png 由 Blender Cycles 渲染。Xiaoman_Studio.blend 包含三份共享网格的实例、弧形背景与柔光，按 F12 重渲染三视图。
- Xiaoman_Master.blend 保存单人母版，432,114 三角面，内嵌 4096 × 4096 的基础色、法线、粗糙度与金属度合并图。默认关闭减面修改器。使用材质预览观察 PBR。
- ../../assets/archive/Xiaoman_Review.glb 为 128,000 三角面的独立预览版，身高暂定 1.70 米，脚底为原点基准，朝向 Godot +Z。turn.png、portrait.png 为 Godot 截图。预览脚本降低高光并以固定粗糙度模拟哑光面料，直接打开 GLB 时照明与材质外观可能不同。
- Xiaoman_Tripo.glb 保留服务端导出文件。Xiaoman_Decoded.glb 解码 Meshopt 并移除量化，仍为服务端坐标系。
- input 下为用户三视图的独立帧。两次原图 SHA-256 均为 60D7D722F1E94D30943FD703674EF246F2C4B3F582E206B6C9E50F50952E6356。侧视可见小满左耳及发卡。

## 可追溯信息

Tripo HD v3.5-20261108，多视图精细几何，450,000 面上限，4K PBR，去光照。生成任务 01a2748f-fc7a-7f07-a968-0ef4aebd941c，模型 01a27491-b47a-772e-9852-40fdd4364897，导出 01a27492-5761-728f-aad1-205172062e42。

## 在 AfterClass 根目录重新构建

以下步骤复用本地解码文件，不调用 Tripo。会覆盖本版本的同名工作文件及截图，手工精修请先另存。

~~~powershell
$blender = 'E:\software\Blender\blender.exe'
$godot = 'E:\develop\Godot_v4.6.1\Godot_v4.6.1-stable_win64_console.exe'
& $blender -b --factory-startup --python-exit-code 1 -P tools/xiaoman_v03/prepare.py
& $blender -b --factory-startup --python-exit-code 1 -P tools/xiaoman_v03/studio.py
& $godot --path . --resolution 1560x1000 --script res://tests/xiaoman_review.gd
~~~

## 进入动画制作前

当前为单网格静态站姿，眼睛保持垂视。需精修刘海和后发层次、眼角及面颊杂色、胸前徽章、侧缝白条和手指间隙。为眼口、肩肘、髋膝补建形变布线，检查双腿内侧和衣摆的连面，再做骨骼、权重与表情。坐姿应核对手与速写本、膝盖与桌板的接触，完成后再适配 scripts/actors/xiaoman.gd 的转头、眨眼、口型和坐立动作。
