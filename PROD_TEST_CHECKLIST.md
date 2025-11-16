# 生产环境测试检查清单

## 配置验证阶段（无需Docker运行）

### ✅ 已完成检查
- [x] `.env.prod` 文件已存在并配置
- [x] `mysql_root_password.txt` 密码文件已创建
- [x] `mysql_user_password.txt` 密码文件已创建
- [x] Docker Compose配置验证通过

### 当前待检查项目

#### 1. 文件完整性检查
```bash
# 检查所有必需文件是否存在
ls -la .env.prod mysql_root_password.txt mysql_user_password.txt
cat docker-compose.prod.yml | grep -E "(image:|environment:|volumes:|secrets:)"
```

#### 2. 密码文件权限检查
```bash
# Windows权限检查
icacls mysql_root_password.txt
icacls mysql_user_password.txt
```

#### 3. 配置语法验证
```bash
# 验证Docker Compose语法
docker compose --env-file .env.prod -f docker-compose.prod.yml config --quiet
echo $?  # 应该返回0表示成功
```

#### 4. 环境变量验证
```bash
# 检查环境变量是否正确加载
docker compose --env-file .env.prod -f docker-compose.prod.yml config
```

## 等待Docker修复后的测试步骤

### 步骤1：基础环境测试
```bash
# 1.1 检查Docker版本
.\make.bat help

# 1.2 验证配置
.\make.bat test-config
```

### 步骤2：服务启动测试
```bash
# 2.1 启动生产环境
.\make.bat prod-start

# 2.2 检查服务状态
.\make.bat prod-health

# 2.3 查看日志
.\make.bat prod-logs
```

### 步骤3：数据库连接测试
```bash
# 3.1 检查容器状态
docker ps | grep mysql

# 3.2 测试数据库连接
docker exec mysql8-prod mysqladmin ping -h localhost -u root -pCAutoD_root_2024!@#$
```

### 步骤4：备份功能测试
```bash
# 4.1 创建测试备份
.\make.bat backup-prod

# 4.2 检查备份文件
ls -la backups/
```

### 步骤5：恢复功能测试
```bash
# 5.1 运行恢复脚本
.\scripts\restore.bat

# 5.2 验证数据完整性
docker exec mysql8-prod mysql -u root -pCAutoD_root_2024!@#$ -e "USE CAutoD; SHOW TABLES;"
```

### 步骤6：监控测试
```bash
# 6.1 检查MySQL Exporter
# 访问 http://localhost:9104/metrics

# 6.2 验证Prometheus指标
Invoke-WebRequest -Uri "http://localhost:9104/metrics" -UseBasicParsing
```

## 测试数据验证

### 数据库初始化验证
```sql
-- 连接后执行以下SQL验证
USE CAutoD;

-- 检查表结构
SHOW TABLES;

-- 检查用户权限
SELECT User, Host FROM mysql.user WHERE User IN ('root', 'lwx');

-- 检查数据库字符集
SELECT DEFAULT_CHARACTER_SET_NAME, DEFAULT_COLLATION_NAME 
FROM INFORMATION_SCHEMA.SCHEMATA 
WHERE SCHEMA_NAME = 'CAutoD';
```

### 备份完整性验证
```bash
# 检查备份文件内容
grep -E "(CREATE TABLE|INSERT INTO)" backups/latest_backup.sql | head -20

# 验证备份文件大小
ls -lh backups/
```

## 性能测试

### 资源限制测试
```bash
# 检查内存限制
docker stats mysql8-prod

# 检查CPU限制
docker exec mysql8-prod cat /sys/fs/cgroup/cpu/cpu.cfs_quota_us
```

### 连接池测试
```bash
# 测试并发连接
for i in {1..10}; do
  docker exec mysql8-prod mysql -u lwx -pCAutoD_prod_2024!@#$ -e "SELECT 1;" &
done
wait
```

## 安全验证

### 网络隔离测试
```bash
# 检查网络配置
docker network ls | grep mysql-network
docker inspect mysql-network
```

### 权限验证
```bash
# 检查文件权限
docker exec mysql8-prod ls -la /var/lib/mysql/
docker exec mysql8-prod ls -la /run/secrets/
```

## 故障排除准备

### 日志收集脚本
```bash
# 创建日志收集脚本
@"
@echo off
echo === Docker状态 ===
docker --version
docker info

echo === 容器状态 ===
docker ps -a

echo === 网络状态 ===
docker network ls

echo === 卷状态 ===
docker volume ls

echo === 服务日志 ===
docker compose --env-file .env.prod -f docker-compose.prod.yml logs --tail=50
"@ > collect_logs.bat
```

### 清理脚本
```bash
# 创建清理脚本（谨慎使用）
@"
@echo off
echo 警告：这将删除所有生产数据！
pause
.\make.bat prod-clean
"@ > cleanup_prod.bat
```