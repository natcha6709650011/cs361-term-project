-- Fresh local MySQL 8.4 bootstrap only. Do NOT run against the live RDS.
-- No mock users, sample bookings, or existing production data.
-- A new empty schema is required; no IF NOT EXISTS and no DROP.
CREATE DATABASE cstu_room_db_bootstrap_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cstu_room_db_bootstrap_test;

-- Source: database/room_types.sql
CREATE TABLE room_types (
    room_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL
);

-- Source: database/rooms.sql
CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_number INT NOT NULL UNIQUE,
    room_type_id INT NOT NULL,
    floor INT NOT NULL,
    capacity INT DEFAULT NULL,
    caretaker_name VARCHAR(100) DEFAULT NULL,
    image_url VARCHAR(500) DEFAULT NULL,
    amenities_json JSON DEFAULT NULL,
    is_partitionable BOOLEAN DEFAULT FALSE,
    is_permanent_locked BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    is_bookable BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_rooms_room_type 
        FOREIGN KEY (room_type_id) REFERENCES room_types(room_type_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Source: database/users.sql
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,

    username VARCHAR(50) NOT NULL UNIQUE,

    user_type ENUM(
        'student',
        'employee'
    ) NOT NULL,

    displayname_th VARCHAR(255),
    displayname_en VARCHAR(255),

    email VARCHAR(255),

    faculty VARCHAR(255),
    program VARCHAR(255),

    education_level ENUM(
        'undergraduate',
        'master',
        'doctoral'
    ),

    program_type ENUM(
        'regular',
        'special'
    ),

    department VARCHAR(255),
    organization VARCHAR(255),

    tu_status VARCHAR(50),
    status_id VARCHAR(20),
    status_work VARCHAR(20),
    status_emp VARCHAR(50),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
);

-- Source: database/roles.sql
CREATE TABLE roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,

    role_name VARCHAR(50) NOT NULL UNIQUE,

    description VARCHAR(255)
);

-- Source: database/users_roles.sql
CREATE TABLE user_roles (
    user_id INT NOT NULL,

    role_id INT NOT NULL,

    PRIMARY KEY (user_id, role_id),

    CONSTRAINT fk_user_roles_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_user_roles_role
        FOREIGN KEY (role_id)
        REFERENCES roles(role_id)
        ON DELETE CASCADE
);

-- Source: database/room_policies.sql
CREATE TABLE room_policies (
    policy_id INT AUTO_INCREMENT PRIMARY KEY,
    room_type_id INT NOT NULL,
    user_type VARCHAR(30) NOT NULL,
    is_allowed BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT fk_room_policies_room_type
        FOREIGN KEY (room_type_id)
        REFERENCES room_types(room_type_id)
        ON DELETE CASCADE,

    CONSTRAINT uq_room_type_user_type
        UNIQUE (room_type_id, user_type)
);

-- Source: database/room_connections.sql
CREATE TABLE room_connections (
    connection_id INT AUTO_INCREMENT PRIMARY KEY,

    room_id_1 INT NOT NULL,
    room_id_2 INT NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_room_connections_room_1
        FOREIGN KEY (room_id_1)
        REFERENCES rooms(room_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_room_connections_room_2
        FOREIGN KEY (room_id_2)
        REFERENCES rooms(room_id)
        ON DELETE CASCADE,

    CONSTRAINT uq_room_connection
        UNIQUE (room_id_1, room_id_2),

    CONSTRAINT chk_different_rooms
        CHECK (room_id_1 < room_id_2)
);

-- Source: database/bookings.sql
CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    user_id INT NULL,
    title VARCHAR(150) NOT NULL,
    request_note VARCHAR(500) NULL,
    participant_count INT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    status ENUM('pending', 'approved', 'rejected', 'cancelled', 'no_show') NOT NULL DEFAULT 'pending',
    attendance_status ENUM('NOT_CHECKED_IN','CHECKED_IN','NO_SHOW','COMPLETED') NOT NULL DEFAULT 'NOT_CHECKED_IN',
    checked_in_at DATETIME NULL,
    actual_usage_start DATETIME NULL,
    actual_usage_end DATETIME NULL,
    no_show_at DATETIME NULL,
    booking_source ENUM('USER_REQUEST','FACILITY_SCHEDULE') NOT NULL DEFAULT 'USER_REQUEST',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_bookings_room 
        FOREIGN KEY (room_id) REFERENCES rooms(room_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
        
    CONSTRAINT fk_bookings_user FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_bookings_user_id (user_id),
    INDEX idx_bookings_no_show (status, attendance_status, start_time),
    INDEX idx_bookings_user_status (user_id, status),
    INDEX idx_schedule_lookup (room_id, start_time, end_time, status)
);

-- Source: database/booking_approvals.sql
CREATE TABLE booking_approvals (
    approval_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    approver_id INT NOT NULL,
    action ENUM('APPROVED', 'REJECTED') NOT NULL,
    reason VARCHAR(500) NULL,
    approved_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_booking_approvals_booking
        FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_booking_approvals_user
        FOREIGN KEY (approver_id) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_approval_booking_time (booking_id, approved_at)
);

-- Source: database/facility_schedules.sql
CREATE TABLE facility_schedules (
    schedule_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    status ENUM('APPROVED', 'CANCELLED') NOT NULL DEFAULT 'APPROVED',
    is_locked BOOLEAN NOT NULL DEFAULT TRUE,
    created_by INT NOT NULL,
    updated_by INT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_facility_schedule_room
        FOREIGN KEY (room_id) REFERENCES rooms(room_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_facility_schedule_creator
        FOREIGN KEY (created_by) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_facility_schedule_updater
        FOREIGN KEY (updated_by) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_facility_schedule_room_time (room_id, status, start_time, end_time)
);

-- Source: database/facility_schedule_rules.sql
CREATE TABLE facility_schedule_rules (
    schedule_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    weekday TINYINT NOT NULL COMMENT '0=Monday, 1=Tuesday, ..., 6=Sunday',
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    valid_from DATE NOT NULL,
    valid_until DATE NOT NULL,
    status ENUM('ACTIVE','CANCELLED') NOT NULL DEFAULT 'ACTIVE',
    created_by INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_facility_rule_weekday CHECK (weekday BETWEEN 0 AND 6),
    CONSTRAINT chk_facility_rule_time CHECK (start_time < end_time),
    CONSTRAINT chk_facility_rule_dates CHECK (valid_from <= valid_until),
    CONSTRAINT fk_facility_rule_room FOREIGN KEY (room_id) REFERENCES rooms(room_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_facility_rule_creator FOREIGN KEY (created_by) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_facility_rule_lookup (room_id, status, weekday, valid_from, valid_until)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Source: database/facility_schedule_rules.sql
CREATE TABLE facility_schedule_exceptions (
    exception_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    schedule_id INT NOT NULL,
    exception_date DATE NOT NULL,
    action ENUM('RELEASE','RESTORE') NOT NULL,
    reason VARCHAR(500) NOT NULL,
    created_by INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_facility_exception_rule FOREIGN KEY (schedule_id)
        REFERENCES facility_schedule_rules(schedule_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_facility_exception_creator FOREIGN KEY (created_by)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_facility_exception_latest (schedule_id, exception_date, exception_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Source: database/room_closures.sql
CREATE TABLE room_closures (
    closure_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    reason VARCHAR(500) NOT NULL,
    previous_is_bookable BOOLEAN NOT NULL DEFAULT TRUE,
    status ENUM('CLOSED','OPENED') NOT NULL DEFAULT 'CLOSED',
    created_by INT NOT NULL,
    closed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    opened_by INT NULL,
    opening_reason VARCHAR(500) NULL,
    opened_at TIMESTAMP NULL,
    CONSTRAINT fk_room_closures_room FOREIGN KEY (room_id) REFERENCES rooms(room_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_room_closures_created_by FOREIGN KEY (created_by) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_room_closures_opened_by FOREIGN KEY (opened_by) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_room_closures_status (room_id, status, closure_id),
    INDEX idx_room_closures_time (closed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Initial reference data: room_types
INSERT INTO room_types (room_type_id, type_name) VALUES
(1, 'ห้องเรียน'),
(2, 'ห้องปฏิบัติการคอมพิวเตอร์'),
(3, 'ห้องประชุม'),
(4, 'Co-Working Space'),
(5, 'ห้องกิจกรรมนักศึกษา'),
(6, 'ห้องแลปเฉพาะทาง'),
(7, 'ห้องพักอาจารย์'),
(8, 'ห้องพักบัณฑิตศึกษา'),
(9, 'ห้องอ่านหนังสือ');

-- Initial reference data: rooms
INSERT INTO rooms (
    room_number, room_type_id, floor, capacity, caretaker_name, 
    image_url, amenities_json, 
    is_partitionable, is_permanent_locked, is_active, is_bookable
) VALUES 
(
    106, 5, 1, NULL, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_134938.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    107, 2, 1, 83, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_134750.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "คอมพิวเตอร์"}, {"item": "โปรเจคเตอร์"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    111, 2, 1, NULL, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_135153.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "คอมพิวเตอร์"}, {"item": "โปรเจคเตอร์"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    213, 2, 2, 60, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_135400.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "คอมพิวเตอร์"}, {"item": "โปรเจคเตอร์"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    214, 3, 2, NULL, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    215, 3, 2, NULL, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    301, 3, 3, 8, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    302, 3, 3, 8, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    303, 3, 3, 8, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    304, 3, 3, 8, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    305, 3, 3, 4, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    306, 1, 3, 48, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140041+(1).jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "คอมพิวเตอร์"}, {"item": "โปรเจคเตอร์"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    307, 4, 3, 32, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_135823.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    308, 1, 3, 70, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140041+(1).jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "คอมพิวเตอร์"}, {"item": "โปรเจคเตอร์"}]', 
    TRUE, FALSE, TRUE, TRUE
),
(
    309, 1, 3, 70, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140041+(1).jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "คอมพิวเตอร์"}, {"item": "โปรเจคเตอร์"}]', 
    TRUE, FALSE, TRUE, TRUE
),
(
    310, 1, 3, 70, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140041+(1).jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "คอมพิวเตอร์"}, {"item": "โปรเจคเตอร์"}]', 
    TRUE, FALSE, TRUE, TRUE
),
(
    311, 1, 3, 35, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140041+(1).jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "คอมพิวเตอร์"}, {"item": "โปรเจคเตอร์"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    312, 1, 3, 35, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140041+(1).jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "คอมพิวเตอร์"}, {"item": "โปรเจคเตอร์"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    313, 4, 3, 54, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_135823.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    314, 3, 3, 8, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    315, 3, 3, 8, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
),
(
    316, 3, 3, 8, NULL, 
    'https://cstu-room-images1.s3.us-east-1.amazonaws.com/20260826_140251.jpg', '[{"item": "โต๊ะ"}, {"item": "เก้าอี้"}, {"item": "ทีวี"}, {"item": "ปลั๊กไฟ"}]', 
    FALSE, FALSE, TRUE, TRUE
);

-- Initial reference data: roles
INSERT INTO roles (
    role_name,
    description
)
VALUES
(
    'APPROVER',
    'สามารถอนุมัติคำขอจองห้อง'
),
(
    'FACILITY_ADMIN',
    'สามารถจัดการห้องและข้อมูลการใช้ห้อง'
);

-- Initial reference data: room_policies
INSERT INTO room_policies
    (room_type_id, user_type, is_allowed)
VALUES
    (1, 'employee', TRUE),
    (1, 'undergraduate', FALSE),
    (1, 'master', FALSE),
    (1, 'doctoral', FALSE),

    (2, 'employee', TRUE),
    (2, 'undergraduate', FALSE),
    (2, 'master', FALSE),
    (2, 'doctoral', FALSE),

    (3, 'employee', TRUE),
    (3, 'undergraduate', TRUE),
    (3, 'master', TRUE),
    (3, 'doctoral', TRUE),

    (4, 'employee', FALSE),
    (4, 'undergraduate', FALSE),
    (4, 'master', TRUE),
    (4, 'doctoral', TRUE),

    (5, 'employee', TRUE),
    (5, 'undergraduate', TRUE),
    (5, 'master', TRUE),
    (5, 'doctoral', TRUE),

    (6, 'employee', FALSE),
    (6, 'undergraduate', FALSE),
    (6, 'master', FALSE),
    (6, 'doctoral', FALSE),

    (7, 'employee', FALSE),
    (7, 'undergraduate', FALSE),
    (7, 'master', FALSE),
    (7, 'doctoral', FALSE),

    (8, 'employee', FALSE),
    (8, 'undergraduate', FALSE),
    (8, 'master', FALSE),
    (8, 'doctoral', FALSE),

    (9, 'employee', FALSE),
    (9, 'undergraduate', FALSE),
    (9, 'master', FALSE),
    (9, 'doctoral', FALSE)

ON DUPLICATE KEY UPDATE
    is_allowed = VALUES(is_allowed);

-- Initial reference data: room_connections
INSERT INTO room_connections
    (room_id_1, room_id_2)
VALUES
    (14, 15),
    (15, 16);

-- Verification (expected: 13 tables, 9 types, 22 rooms, 2 roles,
-- 36 policies, 2 connections; bookings and users empty).
SELECT COUNT(*) AS table_count FROM information_schema.tables WHERE table_schema = DATABASE() AND table_type='BASE TABLE';
SELECT 'room_types' AS table_name, COUNT(*) AS row_count FROM room_types
UNION ALL SELECT 'rooms', COUNT(*) FROM rooms
UNION ALL SELECT 'roles', COUNT(*) FROM roles
UNION ALL SELECT 'room_policies', COUNT(*) FROM room_policies
UNION ALL SELECT 'room_connections', COUNT(*) FROM room_connections
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'bookings', COUNT(*) FROM bookings;
SHOW COLUMNS FROM bookings;
