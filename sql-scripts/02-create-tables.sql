-- 创建数据库
-- 时间戳自动管理 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP | updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
-- 所有关联查询字段（如task_id, conversation_id）均创建索引
-- 统一使用utf8mb4字符集支持全字符集存储
-- 默认存储引擎InnoDB支持事务操作

CREATE DATABASE IF NOT EXISTS CAutoD;
USE CAutoD;

-- 用户表 (users)
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID',
    username VARCHAR(255) UNIQUE NOT NULL COMMENT '用户名',
    email VARCHAR(255) UNIQUE NOT NULL COMMENT '邮箱',
    password_hash VARCHAR(255) NOT NULL COMMENT '密码哈希',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    is_active BOOLEAN DEFAULT TRUE COMMENT '激活状态'
--     FOREIGN KEY (role_id) REFERENCES Role(role_id)   -- 外键关联Role表
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 角色表 (Role)
CREATE TABLE IF NOT EXISTS Role (
	role_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '角色ID',
    permissions VARCHAR(255) COMMENT '权限标识（逗号分隔）',
    user_id INT NOT NULL COMMENT '关联用户ID',
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 权限注册表 (PermissionRegistry)
CREATE TABLE IF NOT EXISTS PermissionRegistry (
    tid INT AUTO_INCREMENT PRIMARY KEY COMMENT '权限ID',
	endpoint VARCHAR(255) NOT NULL COMMENT '路由路径',
    method VARCHAR(10) NOT NULL COMMENT 'HTTP方法',
    perm_code VARCHAR(50) NOT NULL COMMENT '权限标识'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 任务表 (tasks)
CREATE TABLE IF NOT EXISTS tasks (
	task_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '任务ID',
    user_id INT NOT NULL COMMENT '用户ID',
    conversation_id VARCHAR(64) NOT NULL COMMENT '会话ID',
    dify_conversation_id VARCHAR(255) NULL DEFAULT "" COMMENT 'Dify 对话 ID',
    task_type ENUM('geometry', 'optimize') NOT NULL COMMENT '任务类型',
    status ENUM('pending', 'running', 'done', 'failed') NOT NULL COMMENT '任务状态',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_user_id (user_id),
    INDEX idx_conversation_id (conversation_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 几何建模结果表 (geometry_results)
CREATE TABLE IF NOT EXISTS geometry_results (
	geometry_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '几何建模ID',
    task_id INT NOT NULL COMMENT '关联任务ID',
    cad_file_path TEXT COMMENT 'CAD文件路径',
    code_file_path TEXT COMMENT '参数化建模代码路径',
    preview_image_path TEXT COMMENT '模型预览图链接',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_task_id (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 设计优化结果表 (optimization_results)
CREATE TABLE IF NOT EXISTS optimization_results (
	optimization_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '设计优化ID',
    task_id INT NOT NULL COMMENT '关联任务ID',
    optimized_cad_file_path TEXT COMMENT '优化后CAD路径',
    best_params JSON COMMENT '最优参数(JSON)',
    final_volume FLOAT COMMENT '优化后体积',
    final_stress FLOAT COMMENT '优化后应力值',
    constraint_satisfied BOOLEAN COMMENT '约束满足状态',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_task_id (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 会话表：conversations
CREATE TABLE IF NOT EXISTS conversations (
    conversation_id VARCHAR(64) PRIMARY KEY COMMENT '会话唯一标识符',
    user_id INT NOT NULL COMMENT '用户ID',
    title VARCHAR(255) COMMENT '会话标题',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;