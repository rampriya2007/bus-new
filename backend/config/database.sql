-- ============================================
-- BusTrack - Database Setup
-- File: backend/config/database.sql
-- Run this once to set up the database
-- ============================================

CREATE DATABASE IF NOT EXISTS bustrack_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE bustrack_db;

-- ============================================
-- TABLE: students
-- Stores student information and parent contact
-- ============================================
CREATE TABLE IF NOT EXISTS students (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    student_id    VARCHAR(20)  NOT NULL UNIQUE,   -- Student register number, e.g. 23UMS015
    name          VARCHAR(100) NOT NULL,
    class         VARCHAR(20)  DEFAULT NULL,
    route         VARCHAR(30)  DEFAULT NULL,
    parent_phone  VARCHAR(15)  NOT NULL,
    password      VARCHAR(255) NOT NULL,
    fingerprint_id VARCHAR(100) DEFAULT NULL,
    active        TINYINT(1)   DEFAULT 1,
    created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- TABLE: attendance
-- Stores daily attendance records
-- ============================================
CREATE TABLE IF NOT EXISTS attendance (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    student_id    VARCHAR(20)  NOT NULL,
    date          DATE         NOT NULL,
    morning       TINYINT(1)   DEFAULT 0,
    morning_time  TIME         DEFAULT NULL,
    evening       TINYINT(1)   DEFAULT 0,
    evening_time  TIME         DEFAULT NULL,
    created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uniq_student_date (student_id, date),
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- TABLE: sms_log
-- Tracks all SMS notifications sent
-- ============================================
CREATE TABLE IF NOT EXISTS sms_log (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    student_id    VARCHAR(20)  NOT NULL,
    phone         VARCHAR(15)  NOT NULL,
    message       TEXT         NOT NULL,
    type          ENUM('morning_board','evening_board','morning_absent','evening_absent','full_absent') NOT NULL,
    status        ENUM('sent','failed','pending') DEFAULT 'pending',
    api_response  TEXT         DEFAULT NULL,
    sent_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- TABLE: admin_users
-- Admin login accounts
-- ============================================
CREATE TABLE IF NOT EXISTS admin_users (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    name        VARCHAR(100) DEFAULT NULL,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- TABLE: bus_routes
-- Bus route information
-- ============================================
CREATE TABLE IF NOT EXISTS bus_routes (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    route_name   VARCHAR(30)  NOT NULL UNIQUE,
    area         VARCHAR(100) NOT NULL,
    bus_number   VARCHAR(20)  NOT NULL,
    driver_name  VARCHAR(100) NOT NULL,
    driver_phone VARCHAR(15)  NOT NULL,
    morning_time TIME         NOT NULL,
    evening_time TIME         NOT NULL,
    start_point  VARCHAR(100) DEFAULT NULL,
    end_point    VARCHAR(100) DEFAULT NULL,
    total_seats  INT          NOT NULL DEFAULT 40,
    stops        TEXT         DEFAULT NULL,
    active       TINYINT(1)   DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- SEED DATA - Demo Students
-- ============================================
INSERT IGNORE INTO students (student_id, name, class, route, parent_phone, password) VALUES
('23UMS015', 'Guna Selvi B',    'B.Sc.Mathemetics(Aided)', 'A11', '+919876543210', SHA2('student123', 256)),
('23UAI117', 'Hema Priya V',    'B.Sc CS with AI',         'A17', '+918765432109', SHA2('student123', 256)),
('23UND021', 'Monika R',        'B.Sc N&D(Aided)',         'A23', '+917654321098', SHA2('student123', 256)),
('23UCA161', 'Siva Selvi M',    'BCA',                     'A42', '+916543210987', SHA2('student123', 256)),
('23UAI155', 'Vinothini M',     'B.Sc CS with AI',         'A50', '+915432109876', SHA2('student123', 256)),
('23UCO128', 'Vishnu Priya P J','B.Com',                   'A11', '+914321098765', SHA2('student123', 256));

-- SEED DATA - Admin User
INSERT IGNORE INTO admin_users (username, password, name) VALUES
('admin', SHA2('admin123', 256), 'System Administrator');

-- SEED DATA - Bus Routes
INSERT IGNORE INTO bus_routes (route_name, area, bus_number, driver_name, driver_phone, morning_time, evening_time, start_point, end_point, total_seats, stops) VALUES
('A11', 'Kangayam to Kundadam', 'A11', 'Ramesh Kumar', '+919876500001', '07:15:00', '16:30:00', 'Kangayam', 'Kundadam', 40, '["Kangayam","Sampanthampalayam","Thayampalayam","Avinashipalayam","Koduvai","Vanjipalayam","Vengipalayam","Kundadam"]'),
('A17', 'GH to Vellakovil', 'A17', 'Suresh Yadav', '+919876500002', '06:55:00', '16:45:00', 'GH', 'Vellakovil', 38, '["GH","Kalaimattusilai","Moolapalayam","Palliyuthu","Arachalur","Palayakottai","Nathakadaiyur","Kuttapalayam","Metankattuvalasu","Muthur","Mettupalayam","Vellakovil"]'),
('A23', 'Pungamvadi to Dharapuram', 'A23', 'Mahesh Singh', '+919876500003', '07:30:00', '16:15:00', 'Pungamvadi', 'Dharapuram', 42, '["Pungamvadi","Perundurai RS","Ulagapuram","chennaimalai","Nallroad","Kangayam","Vattamalai","Uthuyur","Kullayeepalayam","Dharapuram"]'),
('A42', 'Sangagiri to Vinayaga Mission', 'A42', 'Dinesh Patel', '+919876500004', '07:00:00', '17:00:00', 'Sangagiri', 'Vinayaga Mission', 36, '["Sangagiri","Magudanchanadi","Kakkapalayam","Attayampatti","Elampollai","Vinayaga Mission"]'),
('A50', 'Velayuthampalayam to Modakurichi', 'A50', 'Vijay Sharma', '+919876500005', '07:45:00', '16:00:00', 'Velayuthampalayam', 'Modakurichi', 40, '["Velayuthampalayam","Noyyal","Salapudur","Othakkadai","Ammankovil","Elumathur","Modakurichi"]');

-- ============================================
-- USEFUL QUERIES (for reference)
-- ============================================

-- Get all absent students today:
-- SELECT s.name, s.parent_phone, s.route
-- FROM students s
-- LEFT JOIN attendance a ON s.student_id = a.student_id AND a.date = CURDATE()
-- WHERE a.id IS NULL OR (a.morning = 0 AND a.evening = 0);

-- Get morning-only absentees (boarded morning but not evening):
-- SELECT s.name, s.parent_phone, a.morning_time
-- FROM attendance a
-- JOIN students s ON a.student_id = s.student_id
-- WHERE a.date = CURDATE() AND a.morning = 1 AND a.evening = 0;

-- Monthly attendance summary per student:
-- SELECT student_id,
--   COUNT(*) as total_days,
--   SUM(morning) as morning_present,
--   SUM(evening) as evening_present
-- FROM attendance
-- WHERE MONTH(date) = MONTH(CURDATE()) AND YEAR(date) = YEAR(CURDATE())
-- GROUP BY student_id;
