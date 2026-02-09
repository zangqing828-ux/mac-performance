---
name: mac-performance
description: macOS 开发环境性能优化工具包，专为 MacBook Pro 14英寸（单风扇）设计。诊断 CPU/内存瓶颈、优化 Vitest 配置、管理开发进程、提供散热管理建议。当用户遇到以下情况时使用：(1) 系统卡顿、负载过高 (2) Node/Vitest 进程过多 (3) 内存不足 (4) MacBook 过热降频 (5) 需要优化开发工作流程。提供一键诊断和清理脚本，以及详细的配置优化指南。
---

# Mac 性能优化

## 快速开始

### 诊断问题

```bash
~/.claude/skills/mac-performance/scripts/diagnose-performance.sh
```

**输出信息：**
- CPU 负载分析（1分钟/5分钟负载，核心数对比）
- 内存使用分析（总量、使用率、锁定内存）
- Node.js 进程统计（总数、Vitest Workers）
- 高负载进程 Top 5
- 系统信息（运行时间、用户数）
- **优化建议**（根据诊断结果自动生成）

### 清理进程

```bash
~/.claude/skills/mac-performance/scripts/cleanup-dev.sh
```

**清理内容：**
- Vitest worker 进程
- Vitest 主进程
- Vite 开发服务器
- Next.js 开发服务器

**显示：**
- 清理前后对比（负载、Node 进程数）
- 改善统计

## 使用场景

### 场景 1：系统卡顿/负载过高

**症状：**
- 系统响应迟钝
- 负载 > CPU 核心数
- 应用启动缓慢

**操作：**
1. 运行诊断：`diagnose-performance.sh`
2. 检查 Node 进程数（应该 <10）
3. 如果 Vitest Workers >6，运行 `cleanup-dev.sh`
4. 检查 Vitest 配置（参考下文）

### 场景 2：Vitest 进程爆炸

**症状：**
- 88+ 个 Node 进程
- 多个测试会话累积
- 内存接近 100%

**根本原因：**
- Vitest 默认基于 CPU 核心数创建 worker
- 多次运行测试没有正确清理
- 每个主进程创建 10 个 worker

**解决方案：**
1. **立即清理**
   ```bash
   cleanup-dev.sh
   ```

2. **优化配置**（参见 [Vitest 优化指南](references/vitest-optimization.md)）
   ```typescript
   // vitest.config.ts
   export default defineConfig({
     test: {
       maxThreads: 4,  // 单风扇 MacBook 推荐
       maxWorkers: 4,
       pool: 'forks',
       watch: false,
     }
   })
   ```

### 场景 3：内存不足

**症状：**
- 内存使用 >90%
- 频繁交换（高系统时间占比）
- 应用崩溃

**操作：**
1. 运行诊断查看内存使用
2. 关闭不必要的应用
3. 运行 `cleanup-dev.sh` 清理开发进程
4. 如果仍 >90%，考虑重启

### 场景 4：MacBook 过热降频

**症状：**
- 风扇持续高速运转
- 性能突然下降
- 高系统时间占比（>50%）

**解决方案：**
1. **立即措施**
   ```bash
   cleanup-dev.sh  # 清理进程
   ```

2. **长期优化**（参见 [散热管理指南](references/macos-thermal.md)）
   - 限制并发数（Vitest maxThreads: 4）
   - 使用笔记本支架增加通风
   - 高负载后休息 5-10 分钟

3. **识别降频**
   ```bash
   # 安装温度监控
   gem install iStats
   istats

   # 温度 >100°C 表示降频
   ```

### 场景 5：Claude Code Token 溢出

**症状：**
- API 错误："Request input tokens exceeds maximum context length"
- 上下文累积 190K+

**预防：**（参见 [工作流程指南](references/workflow-best-practices.md)）
- 每 2-3 小时重启 Claude Code 会话
- 避免多次建议"运行测试"
- 使用 TodoWrite 追踪，减少重复读取

## 配置优化

### Vitest 推荐配置

**单风扇 MacBook (14英寸)：**
```typescript
maxThreads: 4
maxWorkers: 4
pool: 'forks'
watch: false
```

**双风扇 MacBook (16英寸)：**
```typescript
maxThreads: 6-8
maxWorkers: 6-8
```

### 定期清理

**添加到 `.zshrc`：**
```bash
alias perf-diag='~/.claude/skills/mac-performance/scripts/diagnose-performance.sh'
alias perf-clean='~/.claude/skills/mac-performance/scripts/cleanup-dev.sh'
```

**使用：**
```bash
perf-diag    # 诊断性能
perf-clean   # 清理进程
```

## 性能指标参考

| 指标 | 正常 | 警告 | 危险 | 操作 |
|------|------|------|------|------|
| 1分钟负载 | <5 | 5-10 | >10 | >5 时运行清理 |
| 内存使用 | <80% | 80-90% | >90% | 关闭应用+清理 |
| Node 进程 | <10 | 10-20 | >20 | 立即清理 |
| Vitest Workers | <6 | 6-10 | >10 | 优化配置+清理 |

## 工作流程建议

### 开发新功能

```
1. perf-diag  # 检查当前状态
2. perf-clean # 清理旧进程
3. 开始开发（Vitest 已配置 maxThreads: 4）
4. 每 1 小时运行 perf-diag
5. 完成后 perf-clean
```

### 使用 Claude Code

```
1. 开启新会话（2-3 小时重启一次）
2. 明确任务范围
3. 使用并行开发（独立任务）
4. 避免多次建议"运行测试"
5. 完成后关闭所有会话
```

### 每日维护

```
1. perf-diag（每天检查一次）
2. perf-clean（完成开发后）
3. 关闭不必要的浏览器标签
4. 感到卡顿时立即清理
```

## 深入阅读

- **[Vitest 配置优化指南](references/vitest-optimization.md)** - 详细的 Vitest 性能调优，包括并发数配置、watch 模式、单次运行模式
- **[工作流程最佳实践](references/workflow-best-practices.md)** - Claude Code 会话管理、并行开发策略、定期清理习惯
- **[macOS 散热管理](references/macos-thermal.md)** - 单风扇散热优化、物理散热辅助、工作习惯调整

## 故障排除

### 问题：清理后负载仍高

**可能原因：**
- 其他应用占用 CPU
- 系统服务异常
- 需要重启

**解决：**
```bash
# 1. 查看高负载进程
perf-diag

# 2. 如果是浏览器，关闭标签
# 3. 如果是系统服务，考虑重启
```

### 问题：Vitest 配置不生效

**检查：**
```bash
# 确认配置文件位置
ls -la vitest.config.ts

# 确认配置内容
cat vitest.config.ts | grep maxThreads
```

### 问题：温度监控不工作

**替代方案：**
```bash
# 使用活动监视器
/Applications/Utilities/Activity\ Monitor.app

# 或使用 Stats（免费）
brew install --cask stats
```

## 资源文件说明

### scripts/

- **diagnose-performance.sh** - 综合性能诊断脚本
  - 检查 CPU 负载、内存使用、Node 进程
  - 识别性能瓶颈
  - 自动生成优化建议

- **cleanup-dev.sh** - 开发环境清理脚本
  - 清理 Vitest/Vite/Next.js 进程
  - 显示清理前后对比
  - 统计改善效果

### references/

- **vitest-optimization.md** - Vitest 配置优化详细指南
- **workflow-best-practices.md** - 工作流程和 Claude Code 使用最佳实践
- **macos-thermal.md** - 单风扇散热管理和物理散热方案

## 总结

这个 skill 提供了完整的性能优化工具链：

1. **诊断** - 识别瓶颈
2. **清理** - 立即缓解
3. **配置** - 长期优化
4. **工作流程** - 预防问题

**关键原则：**
- 软件优化优先（配置限制、定期清理）
- 物理散热辅助（可选）
- 良好的工作习惯（最重要）

记住：**单风扇 MacBook 可以高效工作，但需要主动管理资源**。
