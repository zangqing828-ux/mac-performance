# Vitest 配置优化指南

## 问题：进程爆炸

默认配置下，Vitest 会根据 CPU 核心数创建 worker 进程。在 10 核 CPU 上，这会导致：
- 每次 `vitest` 运行创建 10+ 个 worker
- 多次运行后进程累积（如未正确清理）
- 单风扇 MacBook 难以散热，触发降频

## 解决方案

### 1. 限制并发数

```typescript
// vitest.config.ts
export default defineConfig({
  test: {
    // 单风扇 MacBook 推荐：4 个 worker
    maxThreads: 4,
    maxWorkers: 4,
    pool: 'forks',
  }
})
```

**推荐配置：**
- **单风扇 MacBook** (14英寸): `maxThreads: 4`
- **双风扇 MacBook** (16英寸): `maxThreads: 6-8`
- **高负载场景**: `maxThreads: 2-3`

### 2. 关闭 watch 模式

```typescript
export default defineConfig({
  test: {
    watch: false,  // 避免进程累积
  }
})
```

**何时使用 watch 模式：**
- ✅ 开发时需要频繁重新运行测试
- ❌ CI/CD 环境
- ❌ 性能敏感的场景

### 3. 单次运行模式

```bash
# 使用 --run 标志
vitest --run

# 或者在 package.json 中
{
  "scripts": {
    "test": "vitest --run"
  }
}
```

## 性能对比

| 配置 | Worker 数 | CPU 占用 | 内存占用 | 散热压力 |
|------|----------|---------|---------|---------|
| 默认 | 10+ | 高 | 高 | 严重 |
| 优化后 | 4 | 中 | 中 | 可控 |

## 常见问题

### Q: 限制并发数会不会让测试变慢？

A: 会略微变慢，但整体性能更好：
- 减少上下文切换开销
- 避免热降频（性能下降 30-50%）
- 更稳定的系统响应

### Q: 如何确定最佳并发数？

A: 经验法则：
```
推荐并发数 = CPU 核心数 × 0.4
（10 核 → 4 个，8 核 → 3 个）
```

### Q: 进程累积怎么办？

A: 使用清理脚本：
```bash
~/.claude/scripts/cleanup-dev.sh
```

## 示例配置文件

完整示例：`vitest.config.ts`

```typescript
import { defineConfig } from 'vitest/config'
import react from '@vitejs/plugin-react'
import path from 'path'

export default defineConfig({
  plugins: [react()],
  test: {
    globals: true,
    environment: 'jsdom',
    setupFiles: './src/test/setup.ts',

    // 性能优化配置
    maxThreads: 4,      // 单风扇 MacBook 推荐
    maxWorkers: 4,
    pool: 'forks',
    watch: false,       // 避免进程累积

    coverage: {
      provider: 'v8',
      reporter: ['text', 'json', 'html'],
      exclude: [
        'node_modules/',
        'src/test/',
        '**/*.test.ts',
        '**/*.test.tsx',
        '**/types.ts'
      ]
    }
  },
  resolve: {
    alias: {
      '@': path.resolve(__dirname, './src')
    }
  }
})
```
