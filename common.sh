#!/bin/bash

# 公共配置和函数
# 被其他脚本通过 source 引入

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 获取脚本所在目录，然后回到父目录（工作区根目录）
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
WORKSPACE_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

# 定义项目路径（使用相对路径）
KLINE_CHART_DIR="$WORKSPACE_ROOT/KLineChart"
KLINE_CHART_PRO_DIR="$WORKSPACE_ROOT/klinecharts-pro"
KLINE_CHART_PREVIEW_DIR="$WORKSPACE_ROOT/klinecharts-preview"

# 检查项目目录是否存在
check_dir() {
    if [ ! -d "$1" ]; then
        echo -e "${RED}错误: 目录不存在: $1${NC}"
        exit 1
    fi
}

# 检查并安装 pnpm
check_pnpm() {
    if ! command -v pnpm &> /dev/null; then
        echo -e "${YELLOW}未找到 pnpm，正在安装...${NC}"
        if command -v npm &> /dev/null; then
            npm install -g pnpm
            if [ $? -ne 0 ]; then
                echo -e "${RED}✗ pnpm 安装失败，请手动安装: npm install -g pnpm${NC}"
                exit 1
            fi
            echo -e "${GREEN}✓ pnpm 安装成功${NC}"
        else
            echo -e "${RED}错误: 未找到 npm，无法安装 pnpm${NC}"
            echo -e "${YELLOW}请手动安装 pnpm: npm install -g pnpm${NC}"
            exit 1
        fi
    fi
}

# 构建 KLineChart
build_klinechart() {
    echo -e "${YELLOW}构建 KLineChart...${NC}"
    cd "$KLINE_CHART_DIR"
    check_pnpm
    echo "使用 pnpm 构建..."
    pnpm install
    if [ $? -eq 0 ]; then
        pnpm build
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ KLineChart 构建成功${NC}"
            return 0
        else
            echo -e "${RED}✗ KLineChart 构建失败${NC}"
            return 1
        fi
    else
        echo -e "${RED}✗ KLineChart 依赖安装失败${NC}"
        return 1
    fi
}

# 构建 klinecharts-pro
build_klinechart_pro() {
    local clean_dist=${1:-false}
    echo -e "${YELLOW}构建 klinecharts-pro...${NC}"
    cd "$KLINE_CHART_PRO_DIR"
    
    if [ "$clean_dist" = true ]; then
        rm -rf dist
    fi
    
    # 由于 klinecharts-pro 依赖本地 KLineChart，而 KLineChart 要求使用 pnpm
    # 我们使用 pnpm 来安装依赖，以避免包管理器检查错误
    check_pnpm
    echo "使用 pnpm 安装依赖（避免 KLineChart 的 prepare 脚本检查）..."
    pnpm install
    if [ $? -eq 0 ]; then
        # 构建可以使用 npm 或 pnpm，这里使用 npm 因为原项目使用 npm
        if command -v npm &> /dev/null; then
            npm run build
        else
            pnpm run build
        fi
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ klinecharts-pro 构建成功${NC}"
            return 0
        else
            echo -e "${RED}✗ klinecharts-pro 构建失败${NC}"
            return 1
        fi
    else
        echo -e "${RED}✗ klinecharts-pro 依赖安装失败${NC}"
        return 1
    fi
}

# 构建 klinecharts-preview
build_klinechart_preview() {
    echo -e "${YELLOW}构建 klinecharts-preview...${NC}"
    cd "$KLINE_CHART_PREVIEW_DIR"
    
    check_pnpm
    echo "使用 pnpm 安装依赖（避免 KLineChart 的 prepare 脚本检查）..."
    pnpm install
    if [ $? -eq 0 ]; then
        if command -v npm &> /dev/null; then
            npm run build
        else
            pnpm run build
        fi
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ klinecharts-preview 构建成功${NC}"
            return 0
        else
            echo -e "${RED}✗ klinecharts-preview 构建失败${NC}"
            return 1
        fi
    else
        echo -e "${RED}✗ klinecharts-preview 依赖安装失败${NC}"
        return 1
    fi
}

# 清理 klinecharts-preview 的缓存
clear_preview_cache() {
    echo -e "${YELLOW}清理 klinecharts-preview 的缓存...${NC}"
    cd "$KLINE_CHART_PREVIEW_DIR"
    rm -rf node_modules/.vite
    rm -rf node_modules/.pnpm
    echo -e "${GREEN}✓ 缓存清理完成${NC}"
}

# 重新安装 klinecharts-preview 的依赖
reinstall_preview_deps() {
    echo -e "${YELLOW}重新安装依赖...${NC}"
    cd "$KLINE_CHART_PREVIEW_DIR"
    if command -v pnpm &> /dev/null; then
        pnpm install
    else
        echo -e "${YELLOW}未找到 pnpm，使用 npm 安装...${NC}"
        npm install
    fi
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ 依赖安装成功${NC}"
        return 0
    else
        echo -e "${RED}✗ 依赖安装失败${NC}"
        return 1
    fi
}

