# 水浒群侠传 · 风雪同舟（V4.6）

中文单机战棋游戏的 Godot 工程，加一套本地配音工具。

| 目录 | 内容 |
| --- | --- |
| `Liangshan/` | Godot 工程。用 4.4.1 制作，在 4.7.2 下导入、运行和自测都通过 |
| `配音优化/` | 配音工具：AI 语音生成、录音网页「配音棚」、把语音写进工程 |

## 运行游戏

用 Godot 4.4 或更新的版本导入 `Liangshan/project.godot`，第一次导入等美术资源转换完，再按 F5。

玩法、存档和各项说明见 `Liangshan/README.txt`。

自测（看输出里的 PASS 和退出码）：

```
godot --headless --path Liangshan -- --moves
```

另有 `--check`、`--effects`、`--wars`、`--love`、`--listen`。

## 相对原版改了什么

提交历史里第一个提交是原工程，后面的提交就是改动，可以直接看差异。

- **报招换声**：96 条报招从 eSpeak 机器人声换成神经网络普通话人声，按人物分猛将、少年、儒将、女侠几种音色。
- **普攻改喝声**：普攻和反击不再喊「破阵式」这类招名，改喊「看刀」「看枪」「接招」等短喝，共 40 条，字幕同步显示。绝技、军阵专技和军令照旧报招名。代码在 `game.gd` 的 `pick_cry`、`speak_clip`，对照表在 `calls.gd` 的 `CRIES`。
- **自测**：`--moves` 增加了喝声检查，报招时长上限从 1.05 秒放宽到 2 秒，给真人录音留余地。

## 配音棚

自己给游戏配音用的本地网页。需要 Python 3 和 ffmpeg（要在 PATH 里），不用装别的。

1. 双击 `配音优化/启动配音棚.bat`，或运行 `python 配音优化/studio_server.py --open`。
2. 用 Chrome 或 Edge 打开 http://localhost:8765 。
3. 选一句台词，按空格开始录，喊完再按一次。前后空白和底噪会自动处理，音量对齐到和其他台词一样。
4. 每句可以调「变声」档位，可以和 AI 版、最早的机器人声对比，并选游戏里用哪条。
5. 点右上角「应用到游戏」，选用的语音写进 `Liangshan/audio/`，回 Godot 按 F5 就能听到。

没录的句子继续用 AI 版。自己的录音存在 `配音优化/takes/`，默认不进仓库（见 `.gitignore`）。

## 重新生成 AI 语音

```
pip install edge-tts
python 配音优化/gen_voices.py            # 全部
python 配音优化/gen_voices.py 破阵式      # 只重做招名里含这几个字的
python 配音优化/apply_voices.py          # 写进工程
```

音色、多音字读法和台词表都在 `gen_voices.py` 开头。

## 授权说明

- 字体和 Godot 引擎的许可见 `Liangshan/FontLicense.txt`、`Liangshan/godotLicense.txt`、`Liangshan/GodotThirdParty.txt`。
- AI 语音由微软 Edge 在线语音合成生成，只适合原型和自己试玩。公开发行前请换成有商用授权的语音服务重新生成，或换成自己录的声音。
