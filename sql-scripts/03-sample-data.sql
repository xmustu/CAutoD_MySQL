use CAutoD;

-- 1. 用户注册与角色分配 --

-- 创建新用户
INSERT IGNORE INTO users (username, email, password_hash)
VALUES ('admin', 'admin@example.com', SHA2('securepass123', 256));

-- 创建角色并关联权限
INSERT IGNORE INTO Role (permissions, user_id)
VALUES ('geom_create,opt_run,view_results', LAST_INSERT_ID());

-- 2. 权限管理系统操作 --

-- 注册新API权限
INSERT IGNORE INTO PermissionRegistry (endpoint, method, perm_code)
VALUES 
('/api/geometry', 'POST', 'geom_create'),
('/api/optimize', 'POST', 'opt_run'),
('/api/results', 'GET', 'view_results');

-- 3. 创建会话示例 --

-- 创建新会话
INSERT IGNORE INTO conversations (conversation_id, user_id, title)
VALUES (UUID(), 1, '引擎支架设计会话');

-- 4. 创建示例任务 --

-- 创建几何建模任务
INSERT IGNORE INTO tasks (user_id, conversation_id, task_type, status)
SELECT 1, conversation_id, 'geometry', 'pending'
FROM conversations 
WHERE title = '引擎支架设计会话';

-- 添加几何结果示例
INSERT IGNORE INTO geometry_results (task_id, cad_file_path, code_file_path, preview_image_path)
VALUES (
    (SELECT task_id FROM tasks WHERE task_type = 'geometry' LIMIT 1),
    '/cad/engine_mount_v1.step',
    '/code/parametric_design.py',
    '/previews/engine_mount.png'
);

-- 创建优化任务示例
INSERT IGNORE INTO tasks (user_id, conversation_id, task_type, status)
SELECT user_id, conversation_id, 'optimize', 'pending'
FROM tasks WHERE task_type = 'geometry' LIMIT 1;

-- 添加优化结果示例
INSERT IGNORE INTO optimization_results (task_id, optimized_cad_file_path, best_params, final_volume, final_stress, constraint_satisfied)
VALUES (
    (SELECT task_id FROM tasks WHERE task_type = 'optimize' LIMIT 1),
    '/cad/optimized_engine_mount_v2.step',
    '{"thickness": 8.2, "angle": 45}',
    1200.5,
    85.7,
    TRUE
);