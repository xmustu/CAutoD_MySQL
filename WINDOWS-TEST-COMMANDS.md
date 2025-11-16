# Windows Docker Desktop 测试命令

本文档提供了在 Windows 环境下对本项目进行完整功能测试的命令和步骤。

## 基础环境测试

### 1. 检查Docker环境
```powershell
# 检查Docker版本
docker --version
docker compose --version

# 检查Docker Desktop状态
docker info
```

### 2. 项目快速启动测试
```powershell
# 进入项目目录
cd CAutoD_MySQL

# 使用管理脚本启动开发环境
.\make.bat dev-start

# 检查容器状态
docker compose --env-file .env.dev -f docker-compose.dev.yml ps
```

### 3. 服务健康检查
```powershell
# 检查MySQL开发容器状态
.\make.bat dev-health

# 或直接检查 (注意：此法密码硬编码，不推荐)
docker exec mysql-dev mysqladmin ping -h localhost -u root -pCAutoD_root_2024!@#$

# 查看容器日志
.\make.bat dev-logs
```

## 数据库连接测试

### 4. 使用命令行连接
```powershell
# 如果本地安装了MySQL客户端
mysql -h localhost -P 3306 -u lwx -pi4AIi4AI CAutoD

# 在容器内连接
docker exec -it mysql-dev mysql -u lwx -pi4AIi4AI CAutoD
```

### 5. 使用Adminer Web界面
```
# 浏览器访问
http://localhost:8080

# 连接信息
服务器: mysql
用户名: lwx
密码: i4AIi4AI
数据库: CAutoD
```

### 6. 验证数据表创建
```sql
-- 在MySQL客户端或Adminer中执行
USE CAutoD;
SHOW TABLES;

-- 检查用户表
SELECT * FROM users LIMIT 5;
```

## 生产环境测试

### 7. 启动生产环境
```powershell
# 确保你已经创建了 .env.prod 文件
# 以及对应的密码文件 (mysql_root_password.txt, mysql_user_password.txt)
.\make.bat prod-start
```

### 8. 生产环境健康检查
```powershell
# 此命令会使用 Docker Secrets 安全地检查服务状态
.\make.bat prod-health
```

### 9. 生产环境密码管理
生产环境的密码不再存储于 `.env.prod` 文件中，而是通过 Docker Secrets 机制由以下文件管理，以增强安全性：
- `mysql_root_password.txt`
- `mysql_user_password.txt`

在启动生产环境前，请确保这两个文件存在并且包含正确的密码。

## 备份恢复测试

### 10. 备份功能测试
```powershell
# 测试开发环境备份
.\make.bat backup-dev

# 测试生产环境备份
.\make.bat backup-prod

# 检查备份文件
# 备份文件会保存在 backups/ 目录下，并以日期命名
dir backups\
```

### 11. 恢复功能测试
```powershell
# 运行恢复脚本 (bat)
.\scripts\restore.bat

# 运行恢复脚本 (PowerShell, 已适配Docker)
.\examples\Restore-MySQLBackup.ps1

# 按提示选择备份文件并确认恢复
```

## 完整功能验证

### 12. 数据插入和查询测试
```sql
-- 插入测试用户
INSERT INTO users (username, email, password_hash, created_at) 
VALUES ('testuser', 'test@example.com', 'hashed_password', NOW());

-- 查询验证
SELECT * FROM users WHERE username = 'testuser';
```

### 13. 触发器测试
```sql
-- 测试级联删除触发器
-- 首先查看关联数据 (假设用户id为1)
SELECT COUNT(*) FROM tasks WHERE created_by = 1;

-- 删除用户（应该触发级联删除）
DELETE FROM users WHERE id = 1;

-- 验证关联任务也被删除
SELECT COUNT(*) FROM tasks WHERE created_by = 1;
```

## 清理测试环境

### 14. 清理开发环境
```powershell
# 停止并删除容器和数据卷
.\make.bat dev-clean
```

### 15. 清理生产环境
```powershell
# 停止并删除容器和数据卷 (会提示确认)
.\make.bat prod-clean
```
