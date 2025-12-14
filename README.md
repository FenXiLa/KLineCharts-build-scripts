# KLineCharts 构建脚本

本目录包含了用于构建和运行 KLineCharts 相关项目的脚本。

## 文件结构

- `common.sh` - 公共配置和函数（被其他脚本引用）
- `build-and-run.sh` - 完整构建流程脚本（包含清理缓存功能）

## 脚本说明

### `build-and-run.sh`
构建所有三个项目（KLineChart、klinecharts-pro、klinecharts-preview）并启动预览服务器。

**功能：**
- 自动检查并安装 pnpm（如果需要）
- 按顺序构建 KLineChart、klinecharts-pro、klinecharts-preview
- **自动清理缓存**：清理 klinecharts-pro 的 dist 目录和 klinecharts-preview 的 Vite 缓存
- 构建完成后自动启动 klinecharts-preview 开发服务器

**使用方法：**

从脚本所在目录运行：
```bash
cd KLineCharts-build-scripts
./build-and-run.sh
```

或者从工作区根目录运行：
```bash
./KLineCharts-build-scripts/build-and-run.sh
```

或者从任何位置使用绝对路径运行（根据实际目录调整）：
```bash
/path/to/GitHub/KLineCharts-build-scripts/build-and-run.sh
```

## 目录结构要求

脚本假设以下目录结构：
```
工作区根目录/
├── KLineChart/
├── klinecharts-pro/
├── klinecharts-preview/
└── KLineCharts-build-scripts/
    ├── common.sh              # 公共配置和函数
    ├── build-and-run.sh       # 完整构建脚本（包含清理缓存）
    └── README.md
```

所有路径都使用相对路径，基于脚本所在目录的父目录作为工作区根目录。脚本会自动检测工作区根目录，无需硬编码路径。

## 注意事项

1. **包管理器**：
   - KLineChart 项目必须使用 `pnpm`
   - klinecharts-pro 和 klinecharts-preview 可以使用 `npm` 或 `pnpm`
   - 脚本会自动检查并安装 `pnpm`（如果需要）

2. **构建顺序**：
   - 必须先构建 KLineChart
   - 然后构建 klinecharts-pro（它依赖 KLineChart，会自动清理 dist 目录）
   - 清理 klinecharts-preview 的 Vite 缓存
   - 最后构建 klinecharts-preview（它依赖前两者）

3. **自动清理缓存**：
   - 脚本会自动清理 klinecharts-pro 的 dist 目录
   - 脚本会自动清理 klinecharts-preview 的 Vite 缓存（`.vite` 和 `.pnpm` 目录）
   - 这确保了每次构建都使用最新的代码，避免缓存问题

