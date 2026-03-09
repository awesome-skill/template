# GitHub Actions 构建和发布指南

本项目现已集成 GitHub Actions CI/CD 流程，支持多平台二进制构建和自动发布到 GitHub Release。

## 📦 支持的平台

- **Linux**: amd64, arm64
- **macOS**: amd64 (Intel), arm64 (Apple Silicon)
- **Windows**: amd64, arm64

## 🔨 本地构建

### 构建当前平台

```bash
make build
```

### 构建所有平台

```bash
make build-all
```

### 构建特定平台

```bash
make build-linux-amd64      # Linux amd64
make build-linux-arm64      # Linux arm64
make build-darwin-amd64     # macOS Intel
make build-darwin-arm64     # macOS Apple Silicon
make build-windows-amd64    # Windows amd64
make build-windows-arm64    # Windows arm64
```

构建的二进制文件将位于 `bin/{os}-{arch}/` 目录下。

### 查看版本信息

```bash
./bin/myskill version
```

输出示例：
```
Version:    v1.0.0
Commit:     a1b2c3d
Built:      2026-03-09_13:46:02
Go version: go1.25.5
OS/Arch:    darwin/amd64
```

## 🚀 GitHub Actions 工作流

### CI Workflow (`.github/workflows/ci.yml`)

**触发条件**:
- 推送到 `main`/`master` 分支
- Pull Request 到 `main`/`master` 分支

**执行任务**:
1. 运行测试套件 (`make test`)
2. 运行代码检查 (`make vet`, `make fmt`)
3. 运行 golangci-lint
4. 构建验证（主要平台）

### Release Workflow (`.github/workflows/release.yml`)

**触发条件**:
- 推送 tag (格式: `v*`, 例如 `v1.0.0`)
- 手动触发 (workflow_dispatch)

**执行流程**:
1. **测试阶段**: 运行完整测试套件
2. **构建阶段**: 并行构建所有平台的二进制文件
3. **打包阶段**: 
   - Linux/macOS: 打包为 `.tar.gz`
   - Windows: 打包为 `.zip`
4. **校验阶段**: 生成 `SHA256SUMS` 文件
5. **发布阶段**: 创建 GitHub Release 并上传所有文件

## 📝 发布新版本

### 方法 1: 通过 Git Tag (推荐)

1. 确保所有更改已提交并推送到远程仓库

2. 创建并推送 tag:
```bash
git tag v1.0.0
git push origin v1.0.0
```

3. GitHub Actions 将自动:
   - 运行测试
   - 构建所有平台的二进制
   - 创建 GitHub Release
   - 上传构建产物

### 方法 2: 手动触发

1. 访问 GitHub 仓库的 Actions 页面
2. 选择 "Release" workflow
3. 点击 "Run workflow"
4. 输入要发布的 tag 名称（可选）
5. 点击运行

## 📥 Release 产物

每个 Release 将包含以下文件：

```
myskill-v1.0.0-linux-amd64.tar.gz
myskill-v1.0.0-linux-arm64.tar.gz
myskill-v1.0.0-darwin-amd64.tar.gz
myskill-v1.0.0-darwin-arm64.tar.gz
myskill-v1.0.0-windows-amd64.zip
myskill-v1.0.0-windows-arm64.zip
SHA256SUMS
```

## ✅ 验证下载

用户可以使用 `SHA256SUMS` 文件验证下载的完整性：

```bash
# Linux/macOS
sha256sum -c SHA256SUMS --ignore-missing

# macOS (备用)
shasum -a 256 -c SHA256SUMS --ignore-missing
```

## 🔧 版本信息注入

构建过程中会自动注入以下信息：

- **Version**: Git tag 或 commit hash
- **Commit**: Git commit 短 hash
- **BuildTime**: 构建时间戳（UTC）

这些信息通过 `-ldflags` 注入到 `internal/version` 包中，可以通过 `myskill version` 命令查看。

## 📋 Makefile 命令参考

| 命令 | 说明 |
|------|------|
| `make build` | 构建当前平台的二进制 |
| `make build-all` | 构建所有平台的二进制 |
| `make build-{os}-{arch}` | 构建特定平台 |
| `make test` | 运行测试 |
| `make test-cover` | 运行测试并生成覆盖率报告 |
| `make lint` | 运行所有代码检查 |
| `make fmt` | 格式化代码 |
| `make vet` | 运行 go vet |
| `make clean` | 清理构建产物 |
| `make help` | 显示帮助信息 |

## 🐛 故障排除

### GitHub Actions 失败

1. **测试失败**: 检查 CI workflow 的测试输出
2. **构建失败**: 检查 Release workflow 的构建日志
3. **发布失败**: 确保有 `GITHUB_TOKEN` 权限（默认已配置）

### 本地构建失败

1. 确保 Go 版本为 1.25.5
2. 运行 `go mod tidy` 更新依赖
3. 运行 `make clean` 清理旧的构建产物

### 版本信息不正确

确保在 Git 仓库中构建，并且有提交历史。如果在非 Git 环境中构建，版本将显示为 "dev"。

## 📚 相关文档

- [GitHub Actions 文档](https://docs.github.com/en/actions)
- [Go 交叉编译](https://golang.org/doc/install/source#environment)
- [Semantic Versioning](https://semver.org/)

---

**最后更新**: 2026-03-09
