#!/bin/bash

# 引入公共配置和函数
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
source "$SCRIPT_DIR/common.sh"

cd "$WORKSPACE_ROOT"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  KLineChart 项目构建和运行脚本${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# 检查项目目录是否存在
check_dir "$KLINE_CHART_DIR"
check_dir "$KLINE_CHART_PRO_DIR"
check_dir "$KLINE_CHART_PREVIEW_DIR"

# 1. 构建 KLineChart
echo -e "${YELLOW}[1/4] 构建 KLineChart...${NC}"
if ! build_klinechart; then
    exit 1
fi
echo ""

# 2. 构建 klinecharts-pro（清理 dist 目录）
echo -e "${YELLOW}[2/4] 构建 klinecharts-pro...${NC}"
if ! build_klinechart_pro true; then
    exit 1
fi
echo ""

# 3. 清理 klinecharts-preview 的缓存
echo -e "${YELLOW}[3/4] 清理 klinecharts-preview 缓存...${NC}"
clear_preview_cache
echo ""

# 4. 构建 klinecharts-preview
echo -e "${YELLOW}[4/4] 构建 klinecharts-preview...${NC}"
if ! build_klinechart_preview; then
    exit 1
fi
echo ""

# 5. 启动预览服务器
echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}所有项目构建完成！${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "${YELLOW}启动 klinecharts-preview 预览服务器...${NC}"
echo -e "${BLUE}按 Ctrl+C 停止服务器${NC}"
echo ""

cd "$KLINE_CHART_PREVIEW_DIR"
npm run dev

