# Zaggy

一个用 Zig 从零手写的微型传送带与逻辑工厂仿真游戏（*Shapez* × *Mini-Factorio* × *TIS-100* 风格）。项目采用**“简陋实现 → 暴露痛点 → 重构演进”**的螺旋式路线，从零依赖单文件终端原型起步，逐步过渡到面向数据的高性能仿真引擎。

## 核心原则

- **Zig 版本**：`0.17.1`
- **纯手写源码**：所有 `.zig` 代码均由开发者亲手编写，专注扎实掌握语言机制与底层设计。
- **核心不变量**：确定性仿真 + **物质守恒**（任何物品不得因更新顺序、背压拥堵或并发而凭空消失或复制）。

## 当前进度

- **已完成**：`Ring 0 · Step 1`
  - 10 格一维传送带推进
  - 慢速 Hub（每 3 tick 消费一次）触发的自然背压（Backpressure）堵车与源头停产
  - 仿真结束时校验 `spawned == delivered + on_belt` 物质守恒
- **进行中**：`Ring 0 · Step 2`（开发分支 `feat/ring0-step2`）
  - 升级为二维网格与四向传送带（`> < ^ v`），引入 `struct` 与指针封装，复现并直面拐弯与环形闭环中的扫描顺序问题

完整演进规划（`Ring 0` → `Ring ∞`）见 [`ROADMAP.md`](./ROADMAP.md)。

## 快速运行

环境要求：安装 [Zig](https://ziglang.org/) `0.17.1`。

```bash
# 克隆仓库
git clone https://github.com/zzqDeco/zaggy.git
cd zaggy

# 直接编译并运行（不产生当前目录二进制文件）
zig run main.zig
```

如需生成本地可执行文件：

```bash
zig build-exe main.zig
./main
```

当前 `main` 分支运行输出示例（节选）：

```text
At tick 00 | B _ _ _ _ _ _ _ _ _ |  delivered = 0
...
At tick 09 | A B A B A B A B A B |  delivered = 0
At tick 10 | A B A B A B A B A B |  delivered = 0
At tick 11 | A B A B A B A B A B |  delivered = 0
At tick 12 | B A B A B A B A B A |  delivered = 1
...
At tick 24 | B A B A B A B A B A |  delivered = 5
on_belt = 10, success!
```

## 项目结构

```text
.
├── main.zig      # Ring 0 单文件仿真源码
├── ROADMAP.md    # Ring 0 -> Ring ∞ 螺旋式学习与架构路线图
├── README.md     # 项目说明与开发协作约定
└── .gitignore    # 忽略 Zig 缓存与本地编译产物
```

## 分支管理

仓库采用 **`main` + 按阶段功能分支** 的工作流：

| 分支 | 定位 | 说明 |
| --- | --- | --- |
| `main` | 稳定里程碑主干 | 仅保留已完成且验证通过的阶段成果，随时可编译运行（当前为 `Ring 0 · Step 1`） |
| `feat/ring<N>-step<M>` | 阶段开发分支 | 按路线图逐阶段从 `main` 切出开发，如当前用于下一阶段的 `feat/ring0-step2` |
| `fix/<topic>` / `refactor/<topic>` | 修复或重构分支 | 独立缺陷修复或阶段内结构重构使用 |

日常开发流程示例：

```bash
# 1. 在阶段分支上开发并提交
git checkout feat/ring0-step2
git add -A
git commit -m "feat(ring0-step2): ..."
git push

# 2. 阶段验收通过后合入 main（或通过 GitHub PR 合并）
git checkout main
git merge --no-ff feat/ring0-step2 -m "chore: merge Ring 0 Step 2 into main"
git push origin main

# 3. 从最新的 main 切出下一阶段分支
git checkout -b feat/ring0-step3
git push -u origin feat/ring0-step3
```
