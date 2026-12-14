# 放学以后 · AfterClass

单人第一人称校园叙事原型 v0.5.0，Windows / Godot 4.6.1。成年周远在母校拆除前下了末班车，回到高二开学那天。序章、八章和尾声已串联。含家庭争执、排名压力和短暂闪光。人物使用字幕，环境和动作有声音。

## 运行

Windows 试玩包解压后双击 AfterClass.exe，保持同名 pck 文件与程序相邻。使用系统中文字体，建议打开声音。

源码工程可双击 Play.cmd。启动脚本优先使用同目录下的 Godot_v4.6.1-stable_win64.exe，也会查找 E:\develop\Godot_v4.6.1 下的同名程序。如果安装在其他位置，直接用 Godot 导入 project.godot 后按 F5。

标题页按 E 从头开始。先走近站棚旁的七路车站牌，再去学校铁门查看通知。有存档时，标题页用左右键选段落，回车续玩。游戏中按 H 寻找方向。

| 操作 | 按键 |
| --- | --- |
| 行走、转身 | WASD、鼠标 |
| 近看 | 按住右键或 C |
| 互动、下一句 | E、空格、回车或鼠标左键 |
| 选择 | 鼠标点击、数字 1 或 2，也可以上下键选择后按 E |
| 窗户涂画 | 左键画、右键擦、E 离开，不要求画出特定图案 |
| 提示、全屏 | H、F11 |
| 暂停或返回 | Esc |
| 暂停或结尾时回标题、退出 | R、Q |

## v0.5.0 试玩说明

- 13 个自动存档点，每个点保留最近一次抵达时的进度。包含对白、分支和窗上笔迹。存档在 %APPDATA%\\AfterClass2014 下，afterclass05_test_ 开头的文件供测试使用。换章重玩时，同名节点的记录会更新。
- 新增街景、校门、合影台和搬空的教室。可编辑场景见 tools/EastGate.blend，运行模型见 assets/EastGate.glb。tools/build_east_gate.py 面向 Blender 4.5 后台运行，重新运行会重建这两个文件，手改前另存副本。分组名称与脚本中的显隐控制对应。
- scripts/semester.gd 组织前四章、毕业和成年线，scripts/bookmarks.gd 处理存档。全篇路线见 AfterClass-全篇设计.md，下一批人物见 AfterClass-Tripo角色提示词.md。

- 窗边、校内广播和星期一早读在三维场景里发生。速写本和家长会回执仍可近读。旧插画保留在 assets/memory，新包不再包含它们。
- 根据角色说的话、声音的方向和灯光寻找下一处互动。把小点对准近处物品，出现圆环时按 E。找不到时按 H。星期一回教室后，可以自己走回窗边，看小满留在原座位上的笔。
- 五次对话选择和一次通过行走完成的选择。车票影响成年线细节。是否回头听原带、是否向父亲说出第三张画，决定四种回忆。
- tools/father_v03/Father_Actor.blend 为父亲的 65 骨骼工程。scripts/actor_rig.gd 提供两名角色共用的关节定位与手臂解算。录音机沿用 tools/tape.png 的原画，经过 Tripo、Blender 制成 assets/Recorder.glb。
- 游戏默认载入 assets/Xiaoman_Actor.glb。走近座位时小满会抬头，翻完速写本后收手。傍晚回到座位，等铁盒推到桌边，按 E 或左键接过。交接动作期间暂停会一并冻结动作。
- 小满通过 66 根骨骼摆出坐姿和站姿，双臂根据物品位置计算关节角度。眼神和口型由 Godot 着色器与形变控制，未接入配音。坐立切换仍发生在剧情转场中。
- tools/xiaoman_v03/Xiaoman_Actor.blend 为蒙皮源文件，build_actor.py 从 Rig_Decoded.glb 重新构建。眼睛叠层由 scripts/xiaoman_eyes.gdshader 在引擎里绘制。Preview-Xiaoman.cmd 仍用于查看独立的静态建模稿。
- 启动日志 XIAOMAN_RIG_OK 表示新模型加载成功。可追加 -- --legacy 使用旧分件模型，或 -- --classic 使用早期程序化模型。

## 基础操作与场景

- Tab 暂停并回看对话，滚轮或方向键翻阅。Tab 或 Esc 继续。
- F6 切换旧镜头的低分辨率采样、柔焦与颗粒。字幕和交互字样始终保留清晰度。F7 切换步行晃动，减号与等号调整鼠标灵敏度。这些偏好仅在本次游戏中生效。
- 从三班窗外跟随声音向前，观察四班、五班，再走到楼道尽头。露天场景沿中间的过道到第七排，找左侧的铅笔。广播结束后自由选择方向。最后到大门前的课桌读回执。
- 追加旧校舍布景、墙漆磨损、课桌木纹、窗霜和校门雪景。不同光线下可观察窗户上自己画的内容。
- scripts/props.gd 负责教室和校门细节，court.gd 负责露天场景，surface.gdshader、glass.gdshader、lens.gdshader 负责表面材质与镜头效果。

## 制作范围

全篇为首轮可玩版本，早期章节和毕业线相对短。小满和父亲使用绑定模型。其余人物由字幕或剪影表现，少年宫到达和回程由转场交代。冬季旧校舍由 Godot 组装，新增东门外街区与旧教室采用 Blender 资产。

## 工程

- scenes/main.tscn 和 scripts/main.gd 负责输入、移动、交互、镜头、状态切换。
- scripts/story.gd、scripts/second_half.gd、scripts/memory.gd 包含对话和事件。阅读会涉及剧透。
- scripts/stage.gd、room.gd、winter.gd 和 person.gd 负责场景和角色。按 F5 才能看到完整布景。
- scripts/mist.gd 在窗玻璃上记录笔迹。hud.gd 负责界面和速写本。sound.gd 生成环境音和动作声。
- tests/route.gd 用按键输入和实际碰撞走完整条路线。tests/walk.gd 在渲染模式下检查节点并保存截图。

## 回归测试

在项目目录中使用 PowerShell 运行。两条路线分别选择全部第一项、全部第二项。为两条命令分别追加 --reverse-tape 可反转是否听原带，覆盖另外两个尾声。测试会加速过场，正常完成输出 ROUTE_PASS。最后一条会启动图形渲染并写出 .test 下的测试画面。

```powershell
$godot = 'E:\develop\Godot_v4.6.1\Godot_v4.6.1-stable_win64_console.exe'
& $godot --headless --fixed-fps 60 --path . -- --route
& $godot --headless --fixed-fps 60 --path . -- --route --second
& $godot --headless --fixed-fps 60 --path . -- --check-saves
& $godot --path . -- --shots
```

## 旧版分件角色（--legacy）

- tools/Xiaoman.blend 是小满的分件源文件，使用 Blender 4.5.3 制作。默认显示坐姿，站姿部件在视口内隐藏。两组姿势共用上身。Godot 控制抬头、转头、呼吸、眨眼和简单口型，坐立使用两套部件切换，尚未绑定完整骨骼。
- tools/build_xiaoman.py 是原始建模脚本。用 Blender 后台运行会重新生成并覆盖源文件和 GLB，手工修改前请另存副本。
- scripts/xiaoman.gd 通过 GLTFDocument 直接读取 assets/Xiaoman.glb，不依赖本机 Blender。tools 和 assets 目录带有 .gdignore，避免重复导入。当前提供的是源码工程，日后导出独立版本需确保原始 GLB 一并分发。
- 启动 Godot 时加上 -- --classic 可对比旧版人物。新模型正常载入时日志显示 XIAOMAN_GLTF_OK。

### v0.2.2 美术检查

小满改为齐肩短发、黄色发卡、白衬衫、深蓝运动校服和薄红领巾。手护住速写本，另一只手放在桌下。脸部和眼睛使用顶点色。在 Blender 中选择材质预览查看颜色。外套和领巾的织纹由 Godot 的 scripts/weave.gdshader 计算。Blender 默认隐藏 Standing 子对象，查看站姿时请隐藏 Seated 的子对象，显示 Standing 的子对象，将 Breath 沿 Blender Z 轴上移 0.417 米，渲染时同步切换可见性。

用上文的 $godot 执行以下命令，可分别生成中性光三视图和教室近景。结果在 .test 目录内。

~~~powershell
& $godot --path . --resolution 1560x1000 --script res://tests/turn.gd
& $godot --path . -- --shots --model
~~~
