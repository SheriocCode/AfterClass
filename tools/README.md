# 制作库

运行版只读 [assets](../assets/)。先查[资源目录](../docs/资源目录.md)，再从表中的源工程或生成脚本修改。运行游戏、测试与打包均不需要 Blender。

| 目录或脚本 | 产物与用途 |
| --- | --- |
| [blender](blender/README.md) | 实景建模脚本、可编辑工程以及共用的建模函数。每个场景由资产清单按稳定名连接 GLB 和载入脚本 |
| [base](base/) | [旧铁门](base/east_gate.py) → EastGate.blend → [东门及毕业照](blender/east.py)。操场录音机的两份源模型、一份参考图和[导出](base/recorder.py)。独立的[小满备用模型](base/xiaoman_fallback.py)供绑定版无法加载时使用 |
| [xiaoman_v03](xiaoman_v03/README.md) 和 [father_v03](father_v03/) | 初次绑定的母版、输入与制作记录。build_actor.py 与 build_father.py 写入目录内的 Blender 工程。再用 [actors.py](blender/actors.py) 制作正式模型。Preview-Static.cmd 只看静态原型，Preview-Xiaoman.cmd 看游戏内绑定 |
| [sound](sound/) | [music.py](sound/music.py) 生成六首调频音乐。[score_suite.py](sound/score_suite.py) 引用相同的合成函数生成场景配乐。两者都写入 assets/music |
| [图标](fare_icon.gd) 与 [镜头拼版](contact_print.gd) | 前者输出应用程序图标，后者只供测试。拼版不进入游戏 |
| [清单](manifest.gd) 和 [资源检查](asset_index.gd) | 校验实际安装的资源、外部依赖、重复和漏项。对 GLB 的检查直接读取头部和三角面，不改源文件 |
| [课间纸条与玩家说明](activity_index.gd)、[通用说明底稿](../docs/编写/试玩说明底稿.txt) | 从游戏内纸条生成[玩法与回响](../docs/玩法与回响.md)和随包说明，关联所在章节、脚本和测试 |
| [校读数据](readthrough.gd) 和 [阅读版式](reading.html) | 从六趟正篇与两趟《回北巷》提取对白、选择和书签。可按到访顺序校读，长街的三次到访各有入口。[分场试走](../tests/side_answers.gd)另存五处选择的两种回答，按 D 可以对读。浏览器单文件留在 build，行号通过逐字匹配获得。参见[离线校读](../docs/开发与发布.md#对着两份剧本校读) |
| [实机取景簿](stills.mjs) 和 [版式](stills.html) | 跑完 `release.ps1 -Captures`，可用 `node tools/stills.mjs` 从本轮测试画面中选出一册。只复制清单里的 PNG，逐张校验，再链接到同版离线校读稿。`node tests/stills.mjs` 复查。取景簿不进游戏 |
| [实机短片](record.ps1) · [十三号院](../tests/home_movie.gd) · [一小圈天](../tests/spring_movie.gd) · [编码](encode_movie.py) | 默认去巷里摇面，`-Spring` 进屋找炉筒，沿着留下的照片去小满姥姥家。只录游戏画面和内部混音，原始 AVI、成片与日志独立于玩家存档和发行包 |
| [人物预览](actor_review.gd) | [启动器](../Preview-Xiaoman.cmd)和[取景测试](../tests/portraits.gd)共用，和游戏正式入口分开 |
| [章节检查](story_index.gd)、[场次与分歧](plot_index.gd)、[构建](release.ps1) | 详见[开发与发布](../docs/开发与发布.md) |

## 人物原件与游戏拷贝

外部交接的原始 GLB 放在本地 `assets/incoming/`，或沿用 `assets/actors/AfterClass_角色名.glb`。造型参考放在 `assets/_meta/`。这些文件不进入 Git、资源索引或游戏，换设备时原件需单独保管。正式清单不接受交接名。actors 下的其他模型仍要逐一登记，游戏脚本直接引用交接件也会构建失败。

在项目根目录执行 `Godot_v4.6.1-stable_win64_console.exe --headless --script res://tools/model_intake.gd`。这份[本机盘点脚本](model_intake.gd)只读头部和 JSON，输出 `.test/actor-intake.json`。检查三角面、贴图数量、外部依赖、骨骼和动画。它不会修改或加载角色。重新绑定后以独立的运行名导出，在 [清单](manifest.gd)、[资源索引](asset_index.gd) 和演出脚本中一起接入，再核对站姿、坐姿、走动、眼神和手边道具。

## 已归档的制作件

私人素材留在原处。旧的 0.6 预览拼版、静态开场页、三张旧回忆图和三份已替代的模型导出可从 v0.6.0 标签恢复。不要再把它们放回运行目录。保留的备用模型、制作母版和参考输入都各有用途。文件名末尾的 06、07 表示该组模型的制作代际，游戏版本取自 project.godot。
