# Docker Desktop故障排除指南

## 当前问题分析
Docker Desktop遇到权限访问错误：
```
starting services: initializing Backend API: listening on \\.\pipe\dockerBackendApiServer: open \\.\pipe\dockerBackendApiServer: Access is denied.
```

## 解决方案步骤

### 1. 以管理员身份重启Docker Desktop

**方法一：通过任务管理器**
1. 按 `Ctrl + Shift + Esc` 打开任务管理器
2. 找到所有Docker相关进程并结束任务
3. 以管理员身份运行Docker Desktop

**方法二：通过PowerShell管理员模式**
```powershell
# 以管理员身份运行PowerShell
Get-Process "Docker Desktop" | Stop-Process -Force
Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe" -Verb RunAs
```

### 2. 检查Windows服务权限

```powershell
# 检查Docker服务状态
Get-Service com.docker.service

# 如果服务停止，启动它
Start-Service com.docker.service

# 检查Docker Desktop服务
sc.exe qc com.docker.service
```

### 3. 重置Docker Desktop配置

```powershell
# 重置Docker Desktop到出厂设置
# 警告：这将删除所有容器和镜像
& "C:\Program Files\Docker\Docker\DockerCli.exe" -SwitchDaemon
& "C:\Program Files\Docker\Docker\DockerCli.exe" -ResetToFactoryDefaults
```

### 4. 检查Windows权限设置

```powershell
# 检查当前用户是否在docker-users组
net localgroup docker-users

# 如果不在，添加到组（需要管理员权限）
net localgroup docker-users %USERNAME% /add

# 重启计算机使更改生效
Restart-Computer
```

### 5. 手动创建命名管道

```powershell
# 检查命名管道权限
[System.IO.Directory]::GetFiles("\\\\.\\pipe\") | Where-Object { $_ -like "*docker*" }

# 如果缺失，尝试重新安装Docker Desktop
```

## 临时测试替代方案

如果Docker Desktop暂时无法修复，可以使用以下方法进行测试验证：

### 1. 验证配置文件语法
```bash
# 使用在线验证工具或本地语法检查
docker compose --env-file .env.prod -f docker-compose.prod.yml config
```

### 2. 手动测试脚本
```bash
# 测试密码文件是否存在
type mysql_root_password.txt
type mysql_user_password.txt

# 测试环境变量
docker compose --env-file .env.prod -f docker-compose.prod.yml config --services
```

### 3. 检查文件权限
```bash
# 检查文件权限
icacls mysql_root_password.txt
icacls mysql_user_password.txt
icacls .env.prod
```

## 预期测试流程（修复后）

一旦Docker Desktop修复，按以下顺序测试：

1. **环境验证**
   ```bash
   docker --version
   docker compose --version
   docker info
   ```

2. **配置验证**
   ```bash
   .\make.bat test-config
   ```

3. **启动生产环境**
   ```bash
   .\make.bat prod-start
   ```

4. **健康检查**
   ```bash
   .\make.bat prod-health
   ```

5. **备份测试**
   ```bash
   .\make.bat backup-prod
   ```

6. **恢复测试**
   ```bash
   .\scripts\restore.bat
   ```

## 故障排除记录

请记录以下信息以便进一步诊断：

1. Windows版本：
   ```powershell
   Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion
   ```

2. Docker Desktop版本：
   ```powershell
   Get-ItemProperty HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\* | Where-Object { $_.DisplayName -like "*Docker*" }
   ```

3. 系统事件日志：
   ```powershell
   Get-WinEvent -FilterHashtable @{LogName='Application'; ID=1000,1001} | Where-Object { $_.Message -like "*Docker*" }
   ```