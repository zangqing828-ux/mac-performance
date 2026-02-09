#!/bin/bash
# macOS 开发环境性能诊断脚本
# 用于识别 CPU、内存、进程相关问题

set -e

# 颜色定义
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo "🔍 macOS 性能诊断报告"
echo "===================="
echo ""

# 1. CPU 负载检查
echo "📊 1. CPU 负载分析"
echo "--------------------"

# 获取 CPU 核心数
CORES=$(sysctl -n hw.ncpu)

# 获取负载（兼容不同 macOS 版本）
UPTIME_OUTPUT=$(uptime)
# 从 uptime 输出中提取负载值
LOAD_1MIN=$(echo "$UPTIME_OUTPUT" | sed -n 's/.*load averages*: \([0-9.]*\).*/\1/p' | head -1)
if [ -z "$LOAD_1MIN" ]; then
  # 备用方案：从输出末尾提取最后3个数字
  LOAD_1MIN=$(echo "$UPTIME_OUTPUT" | awk '{print $(NF-2)}')
  LOAD_5MIN=$(echo "$UPTIME_OUTPUT" | awk '{print $(NF-1)}')
  LOAD_15MIN=$(echo "$UPTIME_OUTPUT" | awk '{print $NF}')
else
  LOAD_5MIN=$(echo "$UPTIME_OUTPUT" | sed -n 's/.*load averages*: [0-9.]* \([0-9.]*\).*/\1/p')
  LOAD_15MIN=$(echo "$UPTIME_OUTPUT" | sed -n 's/.*load averages*: [0-9.]* [0-9.]* \([0-9.]*\).*/\1/p')
fi

# 确保变量不为空
LOAD_1MIN=${LOAD_1MIN:-0}
LOAD_5MIN=${LOAD_5MIN:-0}
LOAD_15MIN=${LOAD_15MIN:-0}

# 计算负载百分比
LOAD_PERCENTAGE_1=$(awk "BEGIN {printf \"%.1f\", ($LOAD_1MIN/$CORES)*100}")
LOAD_PERCENTAGE_5=$(awk "BEGIN {printf \"%.1f\", ($LOAD_5MIN/$CORES)*100}")

echo "CPU 核心数: $CORES"
echo "1分钟负载: $LOAD_1MIN ($LOAD_PERCENTAGE_1%)"
echo "5分钟负载: $LOAD_5MIN ($LOAD_PERCENTAGE_5%)"
echo ""

# 负载判断
LOAD_STATUS=$(awk "BEGIN {if ($LOAD_1MIN > $CORES*2) print \"CRITICAL\"; else if ($LOAD_1MIN > $CORES) print \"HIGH\"; else print \"NORMAL\"}")

case $LOAD_STATUS in
  CRITICAL)
    echo -e "${RED}⚠️  负载过高！超过 CPU 核心数的 2 倍${NC}"
    ;;
  HIGH)
    echo -e "${YELLOW}⚠️  负载偏高，建议优化${NC}"
    ;;
  *)
    echo -e "${GREEN}✅ 负载正常${NC}"
    ;;
esac
echo ""

# 2. 内存使用检查
echo "💾 2. 内存使用分析"
echo "--------------------"

# 获取总内存（GB）
TOTAL_MEM_KB=$(sysctl -n hw.memsize | awk '{print $1/1024}')
TOTAL_MEM_GB=$(awk "BEGIN {printf \"%.2f\", $TOTAL_MEM_KB/1024/1024}")

# 获取内存使用详情
VM_STAT_OUTPUT=$(vm_stat)
# macOS 默认页面大小是 16384 bytes
PAGE_SIZE=16384
FREE_PAGES=$(echo "$VM_STAT_OUTPUT" | grep "Pages free:" | awk '{print $3}' | sed 's/\.//' || echo "0")
ACTIVE_PAGES=$(echo "$VM_STAT_OUTPUT" | grep "Pages active:" | awk '{print $3}' | sed 's/\.//' || echo "0")
WIRED_PAGES=$(echo "$VM_STAT_OUTPUT" | grep "Pages wired:" | awk '{print $4}' | sed 's/\.//' || echo "0")

# 确保变量不为空
PAGE_SIZE=${PAGE_SIZE:-16384}
ACTIVE_PAGES=${ACTIVE_PAGES:-0}
WIRED_PAGES=${WIRED_PAGES:-0}

# 计算使用量（GB）
USED_GB=$(awk "BEGIN {printf \"%.2f\", ($ACTIVE_PAGES + $WIRED_PAGES) * $PAGE_SIZE / 1024 / 1024 / 1024}")
WIRED_GB=$(awk "BEGIN {printf \"%.2f\", $WIRED_PAGES * $PAGE_SIZE / 1024 / 1024 / 1024}")

USAGE_PERCENT=$(awk "BEGIN {printf \"%.1f\", ($USED_GB/$TOTAL_MEM_GB)*100}")

echo "总内存: ${TOTAL_MEM_GB} GB"
echo "已使用: ${USED_GB} GB ($USAGE_PERCENT%)"
echo "锁定内存: ${WIRED_GB} GB"
echo ""

# 内存判断
if (( $(echo "$USAGE_PERCENT > 90" | bc -l) )); then
  echo -e "${RED}⚠️  内存严重不足！可能导致频繁交换${NC}"
elif (( $(echo "$USAGE_PERCENT > 80" | bc -l) )); then
  echo -e "${YELLOW}⚠️  内存使用率偏高${NC}"
else
  echo -e "${GREEN}✅ 内存使用正常${NC}"
fi
echo ""

# 3. Node 进程检查
echo "🐘 3. Node.js 进程分析"
echo "--------------------"

NODE_COUNT=$(ps aux | grep -E "node.*vitest|node.*vite" | grep -v grep | wc -l | tr -d ' ')
VITEST_WORKERS=$(ps aux | grep "vitest.*forks" | grep -v grep | wc -l | tr -d ' ')

echo "Node 进程总数: $NODE_COUNT"
echo "Vitest Workers: $VITEST_WORKERS"
echo ""

# 进程判断
if [ "$VITEST_WORKERS" -gt 10 ]; then
  echo -e "${RED}⚠️  Vitest Worker 进程过多！建议限制并发数${NC}"
  echo "   推荐配置: maxThreads: 4, maxWorkers: 4"
elif [ "$VITEST_WORKERS" -gt 6 ]; then
  echo -e "${YELLOW}⚠️  Vitest Worker 进程较多${NC}"
  echo "   对于单风扇 MacBook，建议限制为 4 个"
else
  echo -e "${GREEN}✅ Node 进程数量正常${NC}"
fi
echo ""

# 4. 高负载进程 Top 5
echo "🔥 4. 高负载进程 Top 5"
echo "--------------------"
ps aux | sort -rk 3 | head -6 | awk '{printf "%-10s %5s%% %5s%% %s\n", $1, $3, $4, $11}'
echo ""

# 5. 系统运行时间
echo "⏱️  5. 系统信息"
echo "--------------------"
uptime | awk -F'up ' '{print "系统运行时间: " $2}'
uptime | awk -F'users,' '{print "当前用户数: " $1}' | awk '{print $NF}'
echo ""

# 6. 综合建议
echo "💡 优化建议"
echo "--------------------"

if [ "$LOAD_STATUS" = "CRITICAL" ] || [ "$VITEST_WORKERS" -gt 10 ]; then
  echo -e "${YELLOW}立即执行:${NC}"
  echo "1. 运行清理脚本: cleanup-dev.sh"
  echo "2. 检查 Vitest 配置，限制并发数"
  echo "3. 重启 IDE 和浏览器"
fi

if (( $(echo "$USAGE_PERCENT > 85" | bc -l) )); then
  echo -e "${YELLOW}内存优化:${NC}"
  echo "1. 关闭不必要的应用"
  echo "2. 清理浏览器缓存"
  echo "3. 考虑重启电脑"
fi

if [ "$LOAD_STATUS" = "NORMAL" ] && [ "$VITEST_WORKERS" -le 6 ]; then
  echo -e "${GREEN}✅ 系统运行良好，继续保持良好习惯${NC}"
fi

echo ""
echo "===================="
echo "诊断完成 ✨"
