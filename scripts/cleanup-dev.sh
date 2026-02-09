#!/bin/bash
# 清理开发环境残留进程
# 适用于 macOS 开发环境，清理 Vitest、Vite、Node 等进程

set -e

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🧹 开发环境清理"
echo "================"
echo ""

# 记录清理前的状态
LOAD_BEFORE=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}' | sed 's/,//')
NODE_BEFORE=$(ps aux | grep -E "node" | grep -v grep | wc -l | tr -d ' ')

echo "📊 清理前状态:"
echo "   负载: $LOAD_BEFORE"
echo "   Node 进程: $NODE_BEFORE"
echo ""

# 执行清理
echo "🔄 清理中..."
CLEANED=0

# 清理 Vitest workers
if pkill -f "vitest.*forks" 2>/dev/null; then
  echo -e "${GREEN}✓${NC} 清理 Vitest workers"
  CLEANED=$((CLEANED + 1))
fi

# 清理 Vitest 主进程
if pkill -f "vitest --run" 2>/dev/null; then
  echo -e "${GREEN}✓${NC} 清理 Vitest 主进程"
  CLEANED=$((CLEANED + 1))
fi

# 清理 Vite 开发服务器
if pkill -f "vite.*dev" 2>/dev/null; then
  echo -e "${GREEN}✓${NC} 清理 Vite 开发服务器"
  CLEANED=$((CLEANED + 1))
fi

# 清理 Next.js 开发服务器
if pkill -f "next dev" 2>/dev/null; then
  echo -e "${GREEN}✓${NC} 清理 Next.js 开发服务器"
  CLEANED=$((CLEANED + 1))
fi

# 清理其他 Node 服务（可选，默认不执行）
# if pkill -f "node.*serve" 2>/dev/null; then
#   echo -e "${GREEN}✓${NC} 清理 Node 服务"
#   CLEANED=$((CLEANED + 1))
# fi

echo ""

if [ $CLEANED -eq 0 ]; then
  echo -e "${YELLOW}ℹ️  没有发现需要清理的进程${NC}"
else
  echo -e "${GREEN}✨ 已清理 $CLEANED 类型的进程${NC}"
fi

echo ""

# 等待系统稳定
sleep 2

# 显示清理后的状态
LOAD_AFTER=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}' | sed 's/,//')
NODE_AFTER=$(ps aux | grep -E "node" | grep -v grep | wc -l | tr -d ' ')

echo "📊 清理后状态:"
echo "   负载: $LOAD_AFTER"
echo "   Node 进程: $NODE_AFTER"
echo ""

# 计算改善
LOAD_CHANGE=$(echo "$LOAD_BEFORE $LOAD_AFTER" | awk '{printf "%.1f", ($1-$2)}')
NODE_CHANGE=$((NODE_BEFORE - NODE_AFTER))

if [ "$NODE_CHANGE" -gt 0 ]; then
  echo -e "${GREEN}📈 改善: 减少 $NODE_CHANGE 个 Node 进程${NC}"
fi

echo ""
echo "================"
echo "清理完成 ✨"
