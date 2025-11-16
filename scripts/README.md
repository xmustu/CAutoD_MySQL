# CAutoD MySQL 自动化脚本说明

本文档详细说明了 `scripts` 目录下的自动化脚本，包括备份和恢复脚本，以及如何在不同操作系统上使用它们。

## 核心脚本

- **`backup.sh` / `backup.bat`**: 数据库备份脚本
- **`restore.sh` / `restore.bat`**: 数据库恢复脚本
- **`setup-windows-task.ps1`**: Windows 定时任务设置脚本

---

## Linux/macOS 脚本 (`.sh`) 使用指南

### 1. 备份脚本 (`backup.sh`)

此脚本用于创建数据库的全量备份，并自动清理旧的备份。

#### 使用方法

推荐通过 `Makefile` 调用：
```bash
# 备份开发环境
make backup-dev

# 备份生产环境
make backup-prod
```

手动执行：
```bash
# 语法: bash scripts/backup.sh [dev|prod]

# 备份开发环境 (默认)
bash scripts/backup.sh dev

# 备份生产环境
bash scripts/backup.sh prod
```

#### 功能模块

1.  **环境加载**: 根据传入的参数 (`dev` 或 `prod`) 加载对应的 `.env` 配置文件。
2.  **备份执行**: 
    -   通过 `docker exec` 在容器内执行 `mysqldump`。
    -   包含 `--single-transaction` 确保数据一致性。
    -   备份包含存储过程、事件和触发器。
    -   备份文件以 `.sql` 格式保存在 `backups/` 目录下，并以日期命名。
3.  **文件压缩**: 使用 `gzip` 将 `.sql` 文件压缩为 `.sql.gz` 以节省空间。
4.  **日志记录**: 
    -   在 `logs/backup/` 目录下生成详细的日志文件。
    -   同时在屏幕和日志文件中输出信息。
5.  **过期备份清理**: 
    -   根据 `.env` 文件中的 `RETAIN_DAYS` (默认30天) 变量自动删除旧的备份文件。
    -   自动清理空的日期目录。
6.  **数据库清理 (可选)**:
    -   如果 `.env` 文件中设置了 `AUTO_CLEANUP=true`，脚本会在备份后清空特定的几张业务表。
    -   **警告**: 这是一个危险操作，请仅在确认需求的测试环境中使用。

### 2. 恢复脚本 (`restore.sh`)

此脚本用于从备份文件恢复数据库。

#### 使用方法

```bash
# 直接执行脚本
bash scripts/restore.sh
```

#### 功能模块

1.  **交互式选择**: 脚本会列出 `backups/` 目录中所有可用的 `.sql.gz` 备份文件，并让用户通过输入编号来选择要恢复的文件。
2.  **自动解压**: 自动使用 `gunzip` 将选定的备份文件解压到临时目录。
3.  **执行恢复**: 
    -   通过 `docker exec -i` 命令将解压后的 `.sql` 文件流式传输到容器内的 `mysql` 客户端。
    -   这种方式效率高，且不需要将 SQL 文件复制到容器内部。
4.  **临时文件清理**: 恢复完成后，自动删除解压出的临时 `.sql` 文件。

---

## Windows 脚本 (`.bat` & `.ps1`) 使用指南

### 1. 备份脚本 (`backup.bat`)

此脚本是 `backup.sh` 的 Windows 版本，功能完全相同。

#### 使用方法

推荐通过 `make.bat` 调用：
```batch
REM 备份开发环境
make.bat backup-dev

REM 备份生产环境
make.bat backup-prod
```

手动执行：
```batch
REM 语法: scripts\backup.bat [dev|prod]

REM 备份开发环境 (默认)
scripts\backup.bat dev

REM 备份生产环境
scripts\backup.bat prod
```

#### 功能说明

功能与 `backup.sh` 一致，但为适配 Windows 环境做了以下调整：
- **语法**: 使用 Windows Batch 语法。
- **压缩工具**: 检查并使用 `7z.exe` (如果可用) 进行压缩。
- **清理旧文件**: 使用 `forfiles` 命令清理过期备份。

### 2. 恢复脚本 (`restore.bat`)

此脚本是 `restore.sh` 的 Windows 版本。

#### 使用方法

```batch
REM 直接执行脚本
scripts\restore.bat
```

脚本会以交互方式引导用户选择备份文件并执行恢复。

### 3. 设置定时备份 (`setup-windows-task.ps1`)

这是一个 PowerShell 脚本，用于在 Windows 任务计划程序中创建一个每日定时备份的任务。

#### 使用方法

1.  **以管理员身份** 打开 PowerShell。
2.  允许执行本地脚本：
    ```powershell
    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
    ```
3.  运行设置脚本：
    ```powershell
    # 确保你在项目根目录
    .\scripts\setup-windows-task.ps1
    ```

脚本会引导你完成定时任务的创建，包括任务名称、执行时间和要备份的环境（dev 或 prod）。
