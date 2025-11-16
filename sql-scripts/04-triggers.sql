-- 1. 确保 Role 表中的 user_id 在 users 表中存在
DELIMITER //
CREATE TRIGGER before_role_insert
BEFORE INSERT ON Role
FOR EACH ROW
BEGIN
    IF NEW.user_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM users WHERE user_id = NEW.user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid user_id: User does not exist in users table';
    END IF;
END//

CREATE TRIGGER before_role_update
BEFORE UPDATE ON Role
FOR EACH ROW
BEGIN
    IF NEW.user_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM users WHERE user_id = NEW.user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid user_id: User does not exist in users table';
    END IF;
END//

CREATE TRIGGER before_user_delete
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
    DELETE FROM Role WHERE user_id = OLD.user_id;
END//
DELIMITER ;

-- 2. 确保 conversations 表中的 user_id 在 users 表中存在
DELIMITER //
CREATE TRIGGER before_conversation_insert
BEFORE INSERT ON conversations
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM users WHERE user_id = NEW.user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid user_id: User does not exist in users table';
    END IF;
END//

CREATE TRIGGER before_conversation_update
BEFORE UPDATE ON conversations
FOR EACH ROW
BEGIN
    IF NEW.user_id <> OLD.user_id AND NOT EXISTS (
        SELECT 1 FROM users WHERE user_id = NEW.user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid user_id: User does not exist in users table';
    END IF;
END//

CREATE TRIGGER before_user_delete_conversations
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
    DELETE FROM conversations WHERE user_id = OLD.user_id;
END//
DELIMITER ;

-- 3. 确保 tasks 表中的 user_id 在 users 表中存在
DELIMITER //
CREATE TRIGGER before_task_insert_user
BEFORE INSERT ON tasks
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM users WHERE user_id = NEW.user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid user_id: User does not exist in users table';
    END IF;
END//

CREATE TRIGGER before_task_update_user
BEFORE UPDATE ON tasks
FOR EACH ROW
BEGIN
    IF NEW.user_id <> OLD.user_id AND NOT EXISTS (
        SELECT 1 FROM users WHERE user_id = NEW.user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid user_id: User does not exist in users table';
    END IF;
END//

-- 4. 确保 tasks 表中的 conversation_id 在 conversations 表中存在
CREATE TRIGGER before_task_insert_conversation
BEFORE INSERT ON tasks
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM conversations WHERE conversation_id = NEW.conversation_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid conversation_id: Conversation does not exist';
    END IF;
END//

CREATE TRIGGER before_task_update_conversation
BEFORE UPDATE ON tasks
FOR EACH ROW
BEGIN
    IF NEW.conversation_id <> OLD.conversation_id AND NOT EXISTS (
        SELECT 1 FROM conversations WHERE conversation_id = NEW.conversation_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid conversation_id: Conversation does not exist';
    END IF;
END//

CREATE TRIGGER before_conversation_delete
BEFORE DELETE ON conversations
FOR EACH ROW
BEGIN
    DELETE FROM tasks WHERE conversation_id = OLD.conversation_id;
END//
DELIMITER ;

-- 5. 确保 geometry_results 表中的 task_id 在 tasks 表中存在
DELIMITER //
CREATE TRIGGER before_geometry_result_insert
BEFORE INSERT ON geometry_results
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM tasks WHERE task_id = NEW.task_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid task_id: Task does not exist in tasks table';
    END IF;
END//

CREATE TRIGGER before_geometry_result_update
BEFORE UPDATE ON geometry_results
FOR EACH ROW
BEGIN
    IF NEW.task_id <> OLD.task_id AND NOT EXISTS (
        SELECT 1 FROM tasks WHERE task_id = NEW.task_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid task_id: Task does not exist in tasks table';
    END IF;
END//

CREATE TRIGGER before_task_delete_geometry
BEFORE DELETE ON tasks
FOR EACH ROW
BEGIN
    DELETE FROM geometry_results WHERE task_id = OLD.task_id;
END//
DELIMITER ;

-- 6. 确保 optimization_results 表中的 task_id 在 tasks 表中存在
DELIMITER //
CREATE TRIGGER before_optimization_result_insert
BEFORE INSERT ON optimization_results
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM tasks WHERE task_id = NEW.task_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid task_id: Task does not exist in tasks table';
    END IF;
END//

CREATE TRIGGER before_optimization_result_update
BEFORE UPDATE ON optimization_results
FOR EACH ROW
BEGIN
    IF NEW.task_id <> OLD.task_id AND NOT EXISTS (
        SELECT 1 FROM tasks WHERE task_id = NEW.task_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid task_id: Task does not exist in tasks table';
    END IF;
END//

CREATE TRIGGER before_task_delete_optimization
BEFORE DELETE ON tasks
FOR EACH ROW
BEGIN
    DELETE FROM optimization_results WHERE task_id = OLD.task_id;
END//
DELIMITER ;