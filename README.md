# Mac Performance Optimization

macOS 开发环境性能优化工具包，专为 MacBook Pro 14英寸（单风扇）设计。

## 功能特性

- 🔍 **性能诊断** - 一键检查 CPU、内存、进程状态
- 🧹 **进程清理** - 清理 Vitest、Vite、Next.js 等开发进程
- ⚙️ **配置优化** - Vitest 并发数配置建议
- 🌡️ **散热管理** - 单风扇散热优化指南
- 📋 **工作流程** - Claude Code 会话管理最佳实践

## 快速开始

### 安装

```bash
# 克隆仓库
git clone https://github.com/dingcheng/mac-performance.git ~/.claude/skills/mac-performance

# 添加执行权限
chmod +x ~/.claude/skills/mac-performance/scripts/*.sh
```

### 使用

#### 性能诊断

```bash
~/.claude/skills/mac-performance/scripts/diagnose-performance.sh
```

输出信息包括：
- CPU 负载分析
- 内存使用情况
- Node.js 进程统计
- 高负载进程 Top 5
- 优化建议

#### 清理进程

```bash
~/.claude/skills/mac-performance/scripts/cleanup-dev.sh
```

清理内容：
- Vitest worker 进程
- Vitest 主进程
- Vite 开发服务器
- Next.js 开发服务器

### 添加快捷方式

在 `~/.zshrc` 中添加：

```bash
alias perf-diag='~/.claude/skills/mac-performance/scripts/diagnose-performance.sh'
alias perf-clean='~/.claude/skills/mac-performance/scripts/cleanup-dev.sh'
```

## 使用场景

### 场景 1：Vitest 进程爆炸

**症状：** 88+ 个 Node 进程，内存接近 100%

**解决方案：**
```bash
# 1. 立即清理
perf-clean

# 2. 优化 vitest.config.ts
export default defineConfig({
  test: {
    maxThreads: 4,  // 单风扇 MacBook 推荐
    maxWorkers: 4,
    watch: false,
  }
})
```

### 场景 2：系统卡顿

**症状：** 负载 > CPU 核心数，响应迟钝

**解决方案：**
```bash
# 1. 诊断问题
perf-diag

# 2. 清理进程
perf-clean
```

### 场景 3：MacBook 过热

**症状：** 风扇持续高速，性能突然下降

**解决方案：**
1. 清理进程 (`perf-clean`)
2. 限制并发数 (Vitest maxThreads: 4)
3. 使用笔记本支架增加通风
4. 高负载后休息 5-10 分钟

## 性能指标参考

| 指标 | 正常 | 警告 | 危险 | 操作 |
|------|------|------|------|------|
| 1分钟负载 | <5 | 5-10 | >10 | >5 时运行清理 |
| 内存使用 | <80% | 80-90% | >90% | 关闭应用+清理 |
| Node 进程 | <10 | 10-20 | >20 | 立即清理 |
| Vitest Workers | <6 | 6-10 | >10 | 优化配置+清理 |

## 文档

- [Vitest 配置优化指南](references/vitest-optimization.md)
- [工作流程最佳实践](references/workflow-best-practices.md)
- [macOS 散热管理](references/macos-thermal.md)

## 系统要求

- macOS 12.0+
- MacBook Pro（单风扇或双风扇）
- Bash 或 Zsh

## 适用人群

- 使用 MacBook Pro 14英寸的前端开发者
- 经常运行测试、开发服务器的开发者
- 使用 Claude Code 进行并行开发的用户
- 遇到性能瓶颈需要优化的开发者

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！

## 作者

Created with ❤️ for Mac developers
