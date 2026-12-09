# v-slice-codename-engine

把 **CNE（Codename Engine）的能力**接到 **V-Slice 架构**上的移植工程。

不做双引擎同进程。V-Slice 是唯一宿主，CNE 的东西以「数据 + Module」的形式接进来：CNE 的谱面/舞台/角色 XML 全部转换成 V-Slice 的数据契约，CNE 的事件解释器做成一个 `Module`，舞台坐标偏差通过一个编译期补丁在 `Stage.hx` 里按数据决定。

本仓库不含引擎源码，构建时把宿主引擎（NovaFlare Engine，V-Slice 0.5–0.9 一代）克隆进来再叠加本仓库的改动。

## 仓库里有什么

```
patches/          对宿主引擎的三处补丁
source/funkin/cne/  CNE 兼容层（Module + 事件解释器 + 坐标绑定器）
data/assets/      转换好的 CNE 数据与资源（直接合并进引擎 assets）
tools/            转换器、校验器、资源迁移、真实源码验证脚本
.github/workflows/build-windows.yml   Windows 出包流程
```

## 三处补丁

- `0001-stage-cne-position.patch`：`play/stage/Stage.hx` 的角色坐标改走 `funkin.cne.CneStageBinder.resolveCharacterPosition`。
- `0002-register-cne-module.patch`：`ModuleHandler.loadModuleCache()` 里注册内置 `CneCompatModule`（脚本模块之后、`reorderModuleCache()` 之前，失败只 trace）。
- `0003-data-cne-fields.patch`：给 `StageData`、`StageDataCharacter`、`StageDataProp`、`CharacterData` 补 `@:optional var cne:Dynamic;`。

第三处不是装饰。注册表的 `JsonParser` 默认严格模式，只有版本号对不上才回退 `ignoreUnknownVariables`（`RegistryMacro.hx`），所以数据里的 `cne` 键不声明成字段会直接解析失败、整条数据返回 null。

## 坐标偏差规则

舞台 XML 头声明了 CNE（`<!DOCTYPE codename-engine-stage>`，或根节点 `engine="cne"` / `cne="true"`）就按 CNE 偏差：数据里的坐标是精灵左上角，运行期按 `characterOrigin` 换算成 feet 锚点，原值留在 `cne.rawPosition`。没声明就按 V-Slice 偏差：原值直接用，不做补偿。

## 数据

`data/assets/shared/` 下是 23 首歌 / 67 个难度 / 9 个舞台 / 27 个角色的转换结果，外加 Inst、Voices、舞台图片、角色贴图。校验器的结论是 `charts=67 metadata=23 stages=9 characters=27`、`validate OK`。

## 本地构建（Windows）

```powershell
git clone https://github.com/NovaFlare-Engine-Concentration/FNF-NovaFlare-Engine.git engine
./tools/apply_overlay.ps1 -Engine "$PWD/engine"
cd engine
haxelib git hmm https://github.com/NovaFlare-Engine-haxelib/hmm-3.1.0 70aca779a9d374a6e6b83c18715a3991a147ca37 --skip-dependencies
haxelib run hmm install
./tools/setup-hxcpp-callback-handoff.ps1
./tools/setup-origin-editor-layouts.ps1 -AssetsRoot "$PWD/_build/origin-editor-build-assets"
./tools/setup-novaflare-render-dependencies.ps1 -Component GenerationalGC,ImmixReclaim,RenderThreadRepair,ImageCoordinates,Resolution
haxelib run lime rebuild windows -64
haxelib run lime build windows "-DORIGIN_ASSETS_PATH=$PWD/_build/origin-editor-build-assets"
```

产物在 `engine/export/release/windows/bin`。

前置：Haxe 4.3.7、Visual Studio 2022 生成工具（C++ 桌面工作负载）、Python 3。

## 云端构建

推一个 commit 或手动触发 `build-windows`，跑完在 Actions 页面下载 `windowsBuild` 产物（`export/release/windows/bin` 整个目录）。

## 已知边界

- 引擎侧目前验证到「全工程类型检查零错误」，没有跑过真实渲染。
- `tutorial` 缺 `Voices.ogg`，19 个舞台图集 XML 在 CNE 侧本来就不存在。
- CNE 的 `Alt Anim Note` 在 V-Slice 没有等价物，写成 `<id>-cne-notetypes.json` 旁挂保留。