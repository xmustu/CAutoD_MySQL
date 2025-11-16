# CAutoD MySQL Docker 自动化部署方案

完整的 CAutoD MySQL 8 Docker 自动化部署解决方案，支持开发和生产环境配置，包含健康检查、日志管理、数据持久化和自动化备份恢复。

## 功能特性

- ✅ **CAutoD业务数据库**: 完整的CAutoD系统数据库架构
- ✅ **环境配置分离**: 支持开发(.env.dev)和生产(.env.prod)环境配置  
- ✅ **Windows完全支持**: 原生支持Windows Docker Desktop环境
- ✅ **自动化备份恢复**: Windows/Linux双平台备份恢复脚本
- ✅ **健康检查**: 内置 MySQL 健康检查机制
- ✅ **日志管理**: 完整的日志挂载和管理
- ✅ **数据持久化**: 生产环境数据和日志持久化存储
- ✅ **数据完整性**: 触发器确保关联数据完整性
- ✅ **启动脚本**: 支持启动时自动执行 SQL 初始化脚本

## 项目结构

```
CAutoD_MySQL/
├── .env.example                 # 环境配置模板
├── make.bat                     # Windows管理脚本
├── docker-compose.dev.yml       # 开发环境 Docker Compose
├── docker-compose.prod.yml      # 生产环境 Docker Compose  
├── docker-compose.simple.yml    # 简化版配置（快速启动）
├── Makefile                     # Linux/macOS 管理命令
├── config/
│   └── mysql/
│       ├── dev.cnf             # 开发环境 MySQL 配置
│       └── prod.cnf            # 生产环境 MySQL 配置
├── sql-scripts/                # CAutoD 数据库初始化脚本
│   ├── 01-init-users.sql       # 用户权限初始化
│   ├── 02-create-tables.sql    # CAutoD业务表结构
│   ├── 03-sample-data.sql      # 示例数据
│   └── 04-triggers.sql         # 数据完整性触发器
├── scripts/                    # 自动化脚本目录
│   ├── backup.bat              # Windows备份脚本
│   ├── restore.bat             # Windows恢复脚本
│   ├── backup.sh               # Linux备份脚本
│   └── restore.sh              # Linux恢复脚本
├── backups/                    # 数据库备份目录
└── examples/                   # 原始PowerShell脚本参考
```

## 快速开始

### 1. 环境准备

**Linux/macOS 环境:**
- Docker Engine 20.10+
- Docker Compose v2.0+

**Windows 环境:**
- Docker Desktop for Windows 4.0+
- PowerShell 5.0+ (Windows 10内置)

### 2. 开发环境部署

#### 方法一：使用管理脚本（推荐）

**Linux/macOS:**
```bash
# 克隆项目
git clone <repository-url>
cd CAutoD_MySQL

# 一键启动开发环境
make dev-start

# 检查服务状态
make dev-health

# 查看日志
make dev-logs

# 查看可用命令
make help
```

**Windows:**
```powershell
# 克隆项目
git clone <repository-url>
cd CAutoD_MySQL

# 一键启动开发环境
.\make.bat dev-start

# 检查服务状态
.\make.bat dev-health

# 查看日志
.\make.bat dev-logs

# 查看可用命令
.\make.bat help
```

#### 方法二：使用简化配置（无需修改配置文件）

**跨平台通用:**
```bash
# 直接启动（使用预配置的开发环境）
docker compose -f docker-compose.simple.yml up -d

# 查看服务状态
docker compose -f docker-compose.simple.yml ps

# 查看日志
docker compose -f docker-compose.simple.yml logs -f mysql
```

**或使用管理脚本:**
```bash
# Linux/macOS
make simple-start

# Windows  
.\make.bat simple-start
```

#### 方法三：完整配置方式
```bash
# 复制并修改开发环境配置
cp .env.example .env.dev
# 编辑 .env.dev 配置数据库密码等信息

# 启动开发环境
docker compose --env-file .env.dev -f docker-compose.dev.yml up -d

# 查看服务状态
docker compose --env-file .env.dev -f docker-compose.dev.yml ps
```

**开发环境启动后可用服务：**
- **MySQL 数据库**: `localhost:3306`
- **Adminer 管理界面**: `http://localhost:8080`
- **默认数据库**: `CAutoD`
- **用户名/密码**: `lwx` / ``

### 3. 生产环境部署

```bash
# 复制并修改生产环境配置
cp .env.example .env.prod
# 编辑 .env.prod 配置强密码等生产环境参数

# 创建生产环境数据目录
sudo mkdir -p /opt/mysql-data /opt/mysql-logs
sudo chown -R 999:999 /opt/mysql-data /opt/mysql-logs

# 启动生产环境
docker compose --env-file .env.prod -f docker-compose.prod.yml up -d

# 检查服务健康状态
docker compose --env-file .env.prod -f docker-compose.prod.yml exec mysql mysqladmin ping -h localhost
```

## 配置说明

### 环境变量配置

| 变量名 | 说明 | 开发环境默认值 | 生产环境建议 |
|--------|------|----------------|--------------|
| `MYSQL_ROOT_PASSWORD` | MySQL root 密码 | `dev_root_password123` | 强密码 |
| `MYSQL_DATABASE` | 默认数据库名 | `devdb` | `proddb` |
| `MYSQL_USER` | 应用用户名 | `devuser` | `produser` |
| `MYSQL_PASSWORD` | 应用用户密码 | `dev_password123` | 强密码 |
| `MYSQL_PORT` | 端口映射 | `3306` | `3306` |
| `CONTAINER_NAME` | 容器名称 | `mysql-dev` | `mysql-prod` |

### Docker Compose 配置特点

#### 开发环境 (docker-compose.dev.yml)
- 使用绑定挂载(bind mount)实现 SQL 脚本热更新
- 包含 Adminer 数据库管理界面 (端口 8080)
- 开启详细日志用于调试
- 较宽松的安全设置

#### 生产环境 (docker-compose.prod.yml)
- 使用 Docker 卷持久化数据
- 集成 MySQL Exporter 监控 (端口 9104)
- 优化的性能配置
- 严格的安全设置和资源限制
- 仅内部网络通信，不直接暴露端口

## Makefile 便捷命令

项目包含 Makefile，提供便捷的管理命令：

### 开发环境命令
```bash
make dev-start     # 启动开发环境
make dev-stop      # 停止开发环境
make dev-logs      # 查看开发环境日志
make dev-health    # 检查开发环境健康状态
make dev-clean     # 清理开发环境（删除数据）
```

### 生产环境命令
```bash
make prod-start    # 启动生产环境
make prod-stop     # 停止生产环境
make prod-logs     # 查看生产环境日志
make prod-health   # 检查生产环境健康状态
make prod-clean    # 清理生产环境（删除数据）
```

### 实用工具命令
```bash
make backup-dev    # 创建开发数据库备份
make backup-prod   # 创建生产数据库备份
make test-config   # 测试配置文件语法
make setup-prod-dirs  # 创建生产环境目录
make help         # 显示所有可用命令
```

## SQL 脚本管理

SQL 脚本按文件名顺序执行：

1. **01-init-users.sql**: 创建CAutoD用户和权限
2. **02-create-tables.sql**: 创建CAutoD业务表结构
3. **03-sample-data.sql**: 插入CAutoD示例数据
4. **04-triggers.sql**: 数据完整性触发器

### 创建的用户和权限

项目自动创建以下数据库用户：

| 用户名 | 密码 | 权限 | 用途 |
|--------|------|------|------|
| `lwx` | `` | 完整数据库权限 | CAutoD主用户 |
| `readonly_user` | `readonly_password123` | SELECT | 只读查询用户 |
| `backup_user` | `backup_password123` | SELECT, LOCK TABLES, SHOW VIEW, RELOAD, PROCESS | 备份专用用户 |

### 示例数据表

项目创建了以下CAutoD业务表：

- **users**: 用户信息表
- **Role**: 角色表  
- **PermissionRegistry**: 权限注册表
- **conversations**: 对话表
- **tasks**: 任务表
- **geometry_results**: 几何计算结果表
- **optimization_results**: 优化结果表

### 添加新的初始化脚本

1. 在 `sql-scripts/` 目录下创建新的 `.sql` 文件
2. 使用数字前缀确保执行顺序（如 `04-new-feature.sql`）
3. 重启容器以执行新脚本

## 数据库连接

### 开发环境连接信息
```
Host: localhost
Port: 3306
Database: CAutoD
Username: lwx
Password: 

# Adminer 管理界面
URL: http://localhost:8080
```

### 生产环境连接信息
```
Host: localhost
Port: 3306
Database: proddb
Username: produser
Password: [生产环境密码]

# Prometheus Metrics
URL: http://localhost:9104/metrics
```

## CI/CD 部署

项目集成了 GitHub Actions 自动化部署流程：

### 部署工作流 (.github/workflows/deploy.yml)

**触发条件**:
- 推送到 main 分支
- 创建 Pull Request
- 手动触发

**部署流程**:
1. 配置测试和验证
2. 自动部署到 Staging 环境
3. 生产环境部署（需要手动批准）
4. 健康检查验证

### 健康检查工作流 (.github/workflows/health-check.yml)

**功能**:
- 定时检查数据库健康状态
- 监控磁盘使用情况
- 收集性能指标
- 失败时发送告警

### GitHub Secrets 配置

在 GitHub 项目设置中配置以下 Secrets：

```
# Staging 环境
STAGING_MYSQL_ROOT_PASSWORD
STAGING_MYSQL_PASSWORD
STAGING_MYSQL_HOST
STAGING_MYSQL_PORT
STAGING_MYSQL_USER

# Production 环境
PROD_MYSQL_ROOT_PASSWORD
PROD_MYSQL_PASSWORD
PROD_MYSQL_HOST
PROD_MYSQL_PORT
PROD_MYSQL_USER
```

## 监控和维护

### 日志管理

```bash
# 查看实时日志
docker compose --env-file .env.prod -f docker-compose.prod.yml logs -f mysql

# 查看错误日志
docker compose --env-file .env.prod -f docker-compose.prod.yml exec mysql tail -f /var/log/mysql/error.log

# 查看慢查询日志
docker compose --env-file .env.prod -f docker-compose.prod.yml exec mysql tail -f /var/log/mysql/slow.log
```

### 数据备份

#### 使用 Makefile（推荐）
```bash
# 自动备份到 backups/ 目录
make backup-prod
```

#### 手动备份
```bash
# 使用备份专用用户
docker exec mysql8-dev mysqldump -u backup_user -pbackup_password123 --single-transaction devdb > backup_$(date +%Y%m%d_%H%M%S).sql

# 使用 root 用户（生产环境）
docker compose --env-file .env.prod -f docker-compose.prod.yml exec mysql mysqldump -u root -p proddb > backup_$(date +%Y%m%d_%H%M%S).sql

# 恢复数据库备份
docker compose --env-file .env.prod -f docker-compose.prod.yml exec -T mysql mysql -u root -p proddb < backup_file.sql
```

#### 备份验证
```bash
# 查看备份文件
ls -la backups/

# 检查备份文件内容
head -20 backups/backup_20241221_120000.sql
```

### 性能监控

生产环境集成了 MySQL Exporter，可以与 Prometheus 和 Grafana 集成：

```bash
# 查看 MySQL 指标
curl http://localhost:9104/metrics
```

### 健康检查

```bash
# 手动健康检查
docker compose --env-file .env.prod -f docker-compose.prod.yml exec mysql mysqladmin ping -h localhost

# 查看健康状态
docker compose --env-file .env.prod -f docker-compose.prod.yml ps
```

## 📊 性能测试结果

项目经过完整功能测试，各项指标如下：

### 资源使用情况
- **CPU 使用率**: 0.15% (空闲状态)
- **内存使用**: 363MB / 15.52GB (2.3%)
- **磁盘占用**: ~7.2KB (备份文件)
- **网络I/O**: 726B 上传 / 126B 下载

### 数据库性能
- **最大连接数**: 151 个并发连接
- **字符集**: UTF8MB4 (支持完整Unicode)
- **启动时间**: ~30-60秒 (包含初始化脚本)
- **健康检查**: 通过率 100%

### 功能验证结果
- ✅ **数据持久化**: 重启后数据完整保留
- ✅ **用户权限**: 4种用户权限正确隔离
- ✅ **SQL脚本**: 自动执行并创建5张表、15条记录
- ✅ **备份功能**: 成功生成 7.2KB 备份文件
- ✅ **管理界面**: Adminer 正常访问
- ✅ **健康检查**: 容器状态监控正常

## 故障排查

### 常见问题

1. **容器无法启动**
   ```bash
   # 检查配置文件
   docker compose --env-file .env.prod -f docker-compose.prod.yml config
   
   # 查看容器日志
   docker compose --env-file .env.prod -f docker-compose.prod.yml logs mysql
   ```

2. **数据库连接失败**
   ```bash
   # 检查服务状态
   docker compose --env-file .env.prod -f docker-compose.prod.yml ps
   
   # 测试连接
   docker compose --env-file .env.prod -f docker-compose.prod.yml exec mysql mysqladmin ping
   ```

3. **权限问题**
   ```bash
   # 修复数据目录权限
   sudo chown -R 999:999 /opt/mysql-data /opt/mysql-logs
   ```

4. **初始化脚本未执行**
   ```bash
   # 检查挂载路径
   docker compose --env-file .env.prod -f docker-compose.prod.yml exec mysql ls -la /docker-entrypoint-initdb.d/
   
   # 重新初始化（注意：会删除所有数据）
   docker compose --env-file .env.prod -f docker-compose.prod.yml down -v
   docker compose --env-file .env.prod -f docker-compose.prod.yml up -d
   ```

## 安全建议

1. **密码安全**
   - 使用强密码
   - 定期更换密码
   - 不在代码中硬编码密码

2. **网络安全**
   - 生产环境不直接暴露 MySQL 端口
   - 使用内部网络通信
   - 配置防火墙规则

3. **数据安全**
   - 定期备份数据
   - 启用二进制日志
   - 监控异常访问

4. **容器安全**
   - 使用非 root 用户运行
   - 限制容器权限
   - 定期更新镜像

## 更新日志

### v1.1.0 (2025-08-28)
- ✅ **修复备份恢复系统**: 解决Windows环境下的端口配置和容器检查问题
- ✅ **增强错误处理**: 改进脚本错误检测和日志记录
- ✅ **简化脚本结构**: 优化backup.bat和restore.bat的执行流程
- ✅ **验证测试通过**: 完整备份恢复测试成功
- ✅ **删除测试文件**: 清理测试用脚本，保留正式版本

### v1.0.0 (2025-08-21)
- ✅ 初始版本发布，完整功能测试通过
- ✅ 支持开发和生产环境配置
- ✅ 集成 Docker Compose 自动化部署
- ✅ 添加 GitHub Actions CI/CD 流程
- ✅ 包含完整的监控和日志管理功能
- ✅ 新增 Makefile 便捷管理命令
- ✅ 新增简化版配置 (docker-compose.simple.yml)
- ✅ 完善的用户权限管理和示例数据
- ✅ 自动备份功能和数据持久化验证
- ✅ 资源使用优化，CPU 0.15%，内存 363MB

---

## 🖥️ Windows Docker Desktop 环境指南

> 这是CAutoD MySQL项目在Windows环境下的特别说明和修正

### 系统要求

- **Windows 10/11** 或 Windows Server 2019+
- **Docker Desktop for Windows** 4.0+
- **PowerShell 5.0+**（Windows 10内置）
- **Git for Windows**（可选，用于版本控制）

### Windows环境快速启动

#### 1. 环境配置

```powershell
# 1. 克隆项目（如果还没有）
git clone <repository-url>
cd CAutoD_MySQL

# 2. 创建配置文件
Copy-Item .env.example .env.dev
Copy-Item .env.example .env.prod

# 3. 编辑配置文件（使用记事本或VS Code）
notepad .env.dev
```

#### 2. 启动服务

```powershell
# 方法一：使用简化配置（推荐）
docker compose -f docker-compose.simple.yml up -d

# 方法二：使用开发环境配置
docker compose --env-file .env.dev -f docker-compose.dev.yml up -d

# 检查服务状态
docker compose -f docker-compose.simple.yml ps
```

#### 3. 访问服务

- **MySQL数据库**: `localhost:3306`
- **Adminer管理界面**: http://localhost:8080
- **默认用户**: `lwx` / ``
- **数据库名**: `CAutoD`

### Windows环境特别注意

#### Makefile 命令替换

由于Windows不原生支持Makefile，请使用以下PowerShell命令替代：

| 原Makefile命令 | Windows PowerShell 替代 |
|----------------|------------------------|
| `make dev-start` | `docker compose --env-file .env.dev -f docker-compose.dev.yml up -d` |
| `make dev-stop` | `docker compose --env-file .env.dev -f docker-compose.dev.yml down` |
| `make dev-logs` | `docker compose --env-file .env.dev -f docker-compose.dev.yml logs -f mysql` |
| `make backup-dev` | `scripts\backup.bat dev` |
| `make backup-prod` | `scripts\backup.bat prod` |
| `make dev-health` | `docker compose --env-file .dev.dev -f docker-compose.dev.yml exec mysql mysqladmin ping` |

#### 路径和权限

Windows环境下**不需要**以下Linux操作：
```bash
# 以下命令在Windows下不需要执行
sudo mkdir -p /opt/mysql-data /opt/mysql-logs    # ❌ Linux命令
sudo chown -R 999:999 /opt/mysql-data           # ❌ Linux命令
```

Windows下Docker Desktop会自动处理路径和权限。

#### 文件路径格式

Windows环境已自动适配，配置文件中使用相对路径：
```
MYSQL_DATA_PATH=./data/mysql-dev          # ✅ Windows兼容
MYSQL_LOGS_PATH=./logs/dev                # ✅ Windows兼容
SQL_SCRIPTS_PATH=./sql-scripts            # ✅ Windows兼容
```

### Windows专用脚本

#### 自动备份

修复后的备份系统现在完全兼容Windows环境：

```batch
# 开发环境备份（推荐）
.\scripts\backup.bat dev

# 生产环境备份
.\scripts\backup.bat prod
```

#### 数据恢复

```batch
# 交互式恢复（支持增量恢复）
.\scripts\restore.bat

# 指定环境恢复
.\scripts\restore.bat dev
```

#### 修复后的功能特性
- ✅ **端口配置**: 自动使用127.0.0.1避免localhost解析问题
- ✅ **容器检查**: 不区分大小写的容器名称匹配
- ✅ **错误处理**: 详细的错误提示和日志记录
- ✅ **文件查找**: 支持递归查找备份文件
- ✅ **数据验证**: 恢复前创建临时数据库验证数据完整性

#### 设置定时任务

```powershell
# 以管理员身份运行PowerShell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
.\scripts\setup-windows-task.ps1
```

### Windows环境故障排查

#### 1. Docker Desktop 问题

```powershell
# 检查Docker Desktop状态
docker --version
docker info

# 重启Docker Desktop
# 右键系统托盘的Docker图标 -> Restart Docker Desktop
```

#### 2. 容器启动问题

```powershell
# 查看详细错误信息
docker compose --env-file .env.dev -f docker-compose.dev.yml logs mysql

# 检查端口占用
netstat -ano | findstr :3306

# 强制重建容器
docker compose --env-file .env.dev -f docker-compose.dev.yml up --force-recreate -d
```

#### 3. 权限问题

```powershell
# 以管理员身份运行PowerShell或命令提示符
# Windows: 右键"以管理员身份运行"

# 或在PowerShell中临时提升权限
Start-Process PowerShell -Verb runAs
```

#### 4. 文件共享问题

在Docker Desktop设置中确保启用了文件共享：
1. 打开Docker Desktop
2. 设置 → Resources → File Sharing
3. 确保项目所在驱动器已共享

### Windows环境优化建议

#### 1. 性能优化

```powershell
# 在Docker Desktop设置中调整资源分配
# Settings → Resources → Advanced
# 推荐配置：
# - CPUs: 2-4 cores
# - Memory: 4-8 GB
# - Swap: 1-2 GB
```

#### 2. 存储优化

```powershell
# 定期清理Docker镜像和容器
docker system prune -af --volumes

# 备份文件压缩（需要7-Zip）
# 脚本会自动检测并使用7-Zip压缩备份文件
```

#### 3. 网络配置

```powershell
# 检查Windows防火墙设置
# 确保允许Docker Desktop和MySQL端口(3306)通信

# 如果需要从其他机器访问，修改docker-compose配置：
# ports:
#   - "0.0.0.0:3306:3306"  # 允许所有IP访问
```

### 常用Windows命令速查

```powershell
# 启动服务
docker compose -f docker-compose.simple.yml up -d

# 查看服务状态  
docker compose -f docker-compose.simple.yml ps

# 查看日志
docker compose -f docker-compose.simple.yml logs -f mysql

# 连接数据库
docker exec -it mysql-dev mysql -u lwx -p CAutoD

# 执行备份
scripts\backup.bat dev

# 停止服务
docker compose -f docker-compose.simple.yml down

# 完全清理（删除数据）
docker compose -f docker-compose.simple.yml down -v
```
