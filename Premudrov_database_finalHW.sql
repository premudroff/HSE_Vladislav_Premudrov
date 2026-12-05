DROP DATABASE IF EXISTS university_db;
CREATE DATABASE university_db
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE university_db;

-- =============================================================
-- 1. Справочники
-- =============================================================
CREATE TABLE subject_category (
    category_id   SMALLINT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    CONSTRAINT uq_subject_category_name UNIQUE (category_name),
    CONSTRAINT chk_subject_category_name CHECK (TRIM(category_name) <> '')
) ENGINE=InnoDB;

CREATE TABLE assessment_type (
    assessment_type_id SMALLINT AUTO_INCREMENT PRIMARY KEY,
    name    VARCHAR(50) NOT NULL,
    is_exam BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT uq_assessment_type_name UNIQUE (name),
    CONSTRAINT chk_assessment_type_name CHECK (TRIM(name) <> '')
) ENGINE=InnoDB;

-- =============================================================
-- 2. Основные сущности
-- =============================================================
CREATE TABLE subject (
    subject_id   INT AUTO_INCREMENT PRIMARY KEY,
    subject_name VARCHAR(150) NOT NULL,
    category_id  SMALLINT NOT NULL,
    is_active    BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_subject_name UNIQUE (subject_name),
    CONSTRAINT chk_subject_name CHECK (TRIM(subject_name) <> ''),
    CONSTRAINT fk_subject_category FOREIGN KEY (category_id)
        REFERENCES subject_category(category_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE academic_group (
    group_id   INT AUTO_INCREMENT PRIMARY KEY,
    group_name VARCHAR(50) NOT NULL,
    program    VARCHAR(150),
    faculty    VARCHAR(150),
    CONSTRAINT uq_academic_group_name UNIQUE (group_name),
    CONSTRAINT chk_academic_group_name CHECK (TRIM(group_name) <> '')
) ENGINE=InnoDB;

CREATE TABLE student (
    student_id      INT AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(200) NOT NULL,
    birth_date      DATE NOT NULL,
    email           VARCHAR(150) NOT NULL,
    phone           VARCHAR(30),
    enrollment_year SMALLINT NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'active',
    CONSTRAINT uq_student_email UNIQUE (email),
    CONSTRAINT chk_student_name CHECK (TRIM(full_name) <> ''),
    CONSTRAINT chk_student_birth CHECK (birth_date BETWEEN '1900-01-01' AND '2100-12-31'),
    CONSTRAINT chk_student_email CHECK (REGEXP_LIKE(
        email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}$', 'i')),
    CONSTRAINT chk_student_phone CHECK (
        phone IS NULL OR REGEXP_LIKE(phone, '^[+]?[0-9 ()\\-]{7,30}$')),
    CONSTRAINT chk_student_enroll CHECK (enrollment_year BETWEEN 2000 AND 2100),
    CONSTRAINT chk_student_status CHECK (
        status IN ('active','expelled','graduated','academic_leave'))
) ENGINE=InnoDB;

CREATE TABLE teacher (
    teacher_id  INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(200) NOT NULL,
    birth_date  DATE NOT NULL,
    email       VARCHAR(150) NOT NULL,
    phone       VARCHAR(30),
    department  VARCHAR(150),
    status      VARCHAR(20) NOT NULL DEFAULT 'active',
    CONSTRAINT uq_teacher_email UNIQUE (email),
    CONSTRAINT chk_teacher_name CHECK (TRIM(full_name) <> ''),
    CONSTRAINT chk_teacher_birth CHECK (birth_date BETWEEN '1900-01-01' AND '2100-12-31'),
    CONSTRAINT chk_teacher_email CHECK (REGEXP_LIKE(
        email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}$', 'i')),
    CONSTRAINT chk_teacher_phone CHECK (
        phone IS NULL OR REGEXP_LIKE(phone, '^[+]?[0-9 ()\\-]{7,30}$')),
    CONSTRAINT chk_teacher_status CHECK (status IN ('active','retired','dismissed'))
) ENGINE=InnoDB;

CREATE TABLE academic_period (
    period_id       INT AUTO_INCREMENT PRIMARY KEY,
    academic_year   SMALLINT NOT NULL,
    semester_number SMALLINT NOT NULL,
    start_date      DATE NOT NULL,
    end_date        DATE NOT NULL,
    is_current      BOOLEAN NOT NULL DEFAULT FALSE,
    current_flag    TINYINT GENERATED ALWAYS AS (
        CASE WHEN is_current = 1 THEN 1 ELSE NULL END) STORED,
    CONSTRAINT uq_academic_period UNIQUE (academic_year, semester_number),
    CONSTRAINT uq_academic_period_current UNIQUE (current_flag),
    CONSTRAINT chk_ap_year CHECK (academic_year BETWEEN 2000 AND 2100),
    CONSTRAINT chk_ap_semester CHECK (semester_number IN (1,2)),
    CONSTRAINT chk_ap_dates CHECK (end_date > start_date)
) ENGINE=InnoDB;

-- =============================================================
-- 3. Связующие сущности
-- =============================================================
CREATE TABLE student_group_membership (
    student_id INT NOT NULL,
    group_id   INT NOT NULL,
    period_id  INT NOT NULL,
    PRIMARY KEY (student_id, group_id, period_id),
    CONSTRAINT fk_sgm_student FOREIGN KEY (student_id) REFERENCES student(student_id)
        ON DELETE CASCADE  ON UPDATE CASCADE,
    CONSTRAINT fk_sgm_group FOREIGN KEY (group_id) REFERENCES academic_group(group_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_sgm_period FOREIGN KEY (period_id) REFERENCES academic_period(period_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE teaching_assignment (
    teaching_id INT AUTO_INCREMENT PRIMARY KEY,
    teacher_id  INT NOT NULL,
    subject_id  INT NOT NULL,
    group_id    INT NOT NULL,
    period_id   INT NOT NULL,
    CONSTRAINT uq_teaching UNIQUE (teacher_id, subject_id, group_id, period_id),
    CONSTRAINT fk_ta_teacher FOREIGN KEY (teacher_id) REFERENCES teacher(teacher_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ta_subject FOREIGN KEY (subject_id) REFERENCES subject(subject_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ta_group FOREIGN KEY (group_id) REFERENCES academic_group(group_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ta_period FOREIGN KEY (period_id) REFERENCES academic_period(period_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =============================================================
-- 4. Оценки
-- =============================================================
CREATE TABLE grade (
    grade_id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id         INT NOT NULL,
    teaching_id        INT NOT NULL,
    assessment_type_id SMALLINT NOT NULL,
    grade_value        TINYINT NOT NULL,
    grade_date         DATE NOT NULL,
    comment            TEXT,
    CONSTRAINT fk_grade_student FOREIGN KEY (student_id) REFERENCES student(student_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_grade_teaching FOREIGN KEY (teaching_id)
        REFERENCES teaching_assignment(teaching_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_grade_assessment FOREIGN KEY (assessment_type_id)
        REFERENCES assessment_type(assessment_type_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_grade_value CHECK (grade_value BETWEEN 1 AND 5),
    CONSTRAINT chk_grade_date CHECK (grade_date BETWEEN '2000-01-01' AND '2100-12-31'),
    CONSTRAINT uq_grade UNIQUE (student_id, teaching_id, assessment_type_id, grade_date)
) ENGINE=InnoDB;

-- =============================================================
-- 5. Триггеры (межтабличная валидация, нормализация email)
-- =============================================================
DELIMITER $$

CREATE TRIGGER trg_student_bi BEFORE INSERT ON student
FOR EACH ROW
BEGIN
    SET NEW.email = LOWER(TRIM(NEW.email));
    IF NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'birth_date cannot be in the future';
    END IF;
    IF NEW.enrollment_year > YEAR(CURDATE()) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'enrollment_year cannot be in the future';
    END IF;
END$$

CREATE TRIGGER trg_student_bu BEFORE UPDATE ON student
FOR EACH ROW
BEGIN
    SET NEW.email = LOWER(TRIM(NEW.email));
    IF NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'birth_date cannot be in the future';
    END IF;
    IF NEW.enrollment_year > YEAR(CURDATE()) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'enrollment_year cannot be in the future';
    END IF;
END$$

CREATE TRIGGER trg_teacher_bi BEFORE INSERT ON teacher
FOR EACH ROW
BEGIN
    SET NEW.email = LOWER(TRIM(NEW.email));
    IF NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'birth_date cannot be in the future';
    END IF;
END$$

CREATE TRIGGER trg_teacher_bu BEFORE UPDATE ON teacher
FOR EACH ROW
BEGIN
    SET NEW.email = LOWER(TRIM(NEW.email));
    IF NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'birth_date cannot be in the future';
    END IF;
END$$

CREATE TRIGGER trg_grade_bi BEFORE INSERT ON grade
FOR EACH ROW
BEGIN
    IF NEW.grade_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'grade_date cannot be in the future';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM teaching_assignment ta
        JOIN academic_period ap ON ap.period_id = ta.period_id
        WHERE ta.teaching_id = NEW.teaching_id
          AND NEW.grade_date BETWEEN ap.start_date AND ap.end_date
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'grade_date outside academic period or teaching_id not found';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM teaching_assignment ta
        JOIN student_group_membership sgm
            ON sgm.group_id  = ta.group_id
           AND sgm.period_id = ta.period_id
           AND sgm.student_id = NEW.student_id
        WHERE ta.teaching_id = NEW.teaching_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'student is not a member of the group in this period';
    END IF;
END$$

CREATE TRIGGER trg_grade_bu BEFORE UPDATE ON grade
FOR EACH ROW
BEGIN
    IF NEW.grade_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'grade_date cannot be in the future';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM teaching_assignment ta
        JOIN academic_period ap ON ap.period_id = ta.period_id
        WHERE ta.teaching_id = NEW.teaching_id
          AND NEW.grade_date BETWEEN ap.start_date AND ap.end_date
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'grade_date outside academic period or teaching_id not found';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM teaching_assignment ta
        JOIN student_group_membership sgm
            ON sgm.group_id  = ta.group_id
           AND sgm.period_id = ta.period_id
           AND sgm.student_id = NEW.student_id
        WHERE ta.teaching_id = NEW.teaching_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'student is not a member of the group in this period';
    END IF;
END$$

DELIMITER ;

-- =============================================================
-- 6. Процедура удаления данных
-- =============================================================
DELIMITER $$
CREATE PROCEDURE deactivate_subject(IN p_subject_id INT)
BEGIN
    UPDATE subject SET is_active = FALSE WHERE subject_id = p_subject_id;
    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'subject not found';
    END IF;
END$$
DELIMITER ;

-- =============================================================
-- 7. Наполнение данными
-- =============================================================

-- 7.1. Справочники
INSERT INTO subject_category (category_id, category_name) VALUES
(1, 'Математический'),
(2, 'Гуманитарный'),
(3, 'Прочий');

INSERT INTO assessment_type (assessment_type_id, name, is_exam) VALUES
(1, 'Экзамен',     TRUE),
(2, 'Зачёт',       FALSE),
(3, 'Контрольная', FALSE);

-- 7.2. Учебные периоды
INSERT INTO academic_period
    (period_id, academic_year, semester_number, start_date, end_date, is_current) VALUES
(1, 2023, 1, '2023-09-01', '2023-12-31', FALSE),
(2, 2023, 2, '2024-02-01', '2024-06-30', FALSE),
(3, 2024, 1, '2024-09-01', '2024-12-31', FALSE),
(4, 2024, 2, '2025-02-01', '2025-06-30', FALSE),
(5, 2025, 1, '2025-09-01', '2025-12-31', FALSE),
(6, 2025, 2, '2026-02-01', '2026-06-30', FALSE),
(7, 2026, 1, '2026-09-01', '2026-12-31', TRUE);

-- 7.3. Учебные группы
INSERT INTO academic_group (group_id, group_name, program, faculty) VALUES
(1, 'ИУ7-31Б', 'Программная инженерия',       'ИУ'),
(2, 'ИУ7-32Б', 'Программная инженерия',       'ИУ'),
(3, 'ИУ7-33Б', 'Информационная безопасность', 'ИУ');

-- 7.4. Студенты
INSERT INTO student (student_id, full_name, birth_date, email, phone, enrollment_year, status) VALUES
(1,  'Алексеев Алексей Алексеевич',   '2005-01-15', 'alekseev@example.com',   '+7 999 100-00-01', 2023, 'active'),
(2,  'Борисова Мария Ивановна',       '2005-03-22', 'borisova@example.com',   '+7 999 100-00-02', 2023, 'active'),
(3,  'Волков Дмитрий Сергеевич',      '2005-07-10', 'volkov@example.com',     '+7 999 100-00-03', 2023, 'active'),
(4,  'Григорьева Ольга Петровна',     '2006-02-14', 'grigorieva@example.com', '+7 999 100-00-04', 2024, 'active'),
(5,  'Иванов Иван Иванович',          '2007-04-18', 'ivanov@example.com',     '+7 999 100-00-05', 2025, 'active'),
(6,  'Дмитриев Андрей Викторович',    '2006-05-30', 'dmitriev@example.com',   '+7 999 100-00-06', 2024, 'active'),
(7,  'Егорова Наталья Александровна', '2006-08-12', 'egorova@example.com',    '+7 999 100-00-07', 2024, 'active'),
(8,  'Жуков Максим Олегович',         '2006-11-25', 'zhukov@example.com',     '+7 999 100-00-08', 2024, 'active'),
(9,  'Зимина Татьяна Юрьевна',        '2006-03-08', 'zimina@example.com',     '+7 999 100-00-09', 2024, 'active'),
(10, 'Кириллова Анна Дмитриевна',     '2007-06-17', 'kirillova@example.com',  '+7 999 100-00-10', 2025, 'active'),
(11, 'Лебедев Павел Сергеевич',       '2007-09-09', 'lebedev@example.com',    '+7 999 100-00-11', 2025, 'active'),
(12, 'Морозова Софья Андреевна',      '2007-12-01', 'morozova@example.com',   '+7 999 100-00-12', 2025, 'active');

-- 7.5. Преподаватели
INSERT INTO teacher (teacher_id, full_name, birth_date, email, phone, department, status) VALUES
(1, 'Петров Пётр Петрович',        '1975-05-10', 'petrov@example.com',    '+7 999 200-00-01', 'Высшая математика',     'active'),
(2, 'Сидоров Сидор Сидорович',     '1980-08-20', 'sidorov@example.com',   '+7 999 200-00-02', 'Высшая математика',     'active'),
(3, 'Иванова Анна Сергеевна',      '1972-11-15', 'ivanova@example.com',   '+7 999 200-00-03', 'Философия',             'active'),
(4, 'Кузнецов Дмитрий Андреевич',  '1985-02-28', 'kuznetsov@example.com', '+7 999 200-00-04', 'Программная инженерия', 'active'),
(5, 'Смирнова Елена Владимировна', '1978-09-05', 'smirnova@example.com',  '+7 999 200-00-05', 'История',               'active'),
(6, 'Попов Алексей Николаевич',    '1982-04-12', 'popov@example.com',     '+7 999 200-00-06', 'Программная инженерия', 'active');

-- 7.6. Предметы
INSERT INTO subject (subject_id, subject_name, category_id, is_active) VALUES
(1,  'Математический анализ',        1, TRUE),
(2,  'Линейная алгебра',             1, TRUE),
(3,  'Дискретная математика',        1, TRUE),
(4,  'Теория вероятностей',          1, TRUE),
(5,  'Философия',                    2, TRUE),
(6,  'История',                      2, TRUE),
(7,  'Иностранный язык',             2, TRUE),
(8,  'Программирование',             3, TRUE),
(9,  'Базы данных',                  3, TRUE),
(10, 'Компьютерные сети',            3, TRUE),
(11, 'Алгоритмы и структуры данных', 3, TRUE);

-- 7.7. Членство студентов в группах
INSERT INTO student_group_membership (student_id, group_id, period_id) VALUES
(1,1,1),(1,1,2),(1,1,3),(1,1,4),(1,1,5),(1,1,6),(1,1,7),
(2,1,1),(2,1,2),(2,1,3),(2,1,4),(2,1,5),(2,1,6),(2,1,7),
(3,1,1),(3,1,2),(3,1,3),(3,1,4),(3,1,5),(3,1,6),(3,1,7),
(4,1,3),(4,1,4),(4,1,5),(4,1,6),(4,1,7),
(5,1,5),(5,1,6),(5,1,7),
(6,2,3),(6,2,4),(6,2,5),(6,2,6),(6,2,7),
(7,2,3),(7,2,4),(7,2,5),(7,2,6),(7,2,7),
(8,2,3),(8,2,4),(8,2,5),(8,2,6),(8,2,7),
(10,2,5),(10,2,6),(10,2,7),
(11,2,5),(11,2,6),(11,2,7),
(9,3,5),(9,3,6),(9,3,7),
(12,3,5),(12,3,6),(12,3,7);

-- 7.8. Назначения преподавания
INSERT INTO teaching_assignment (teaching_id, teacher_id, subject_id, group_id, period_id) VALUES
(1,1,1,1,1),(2,4,8,1,1),
(3,1,2,1,2),(4,3,5,1,2),
(5,1,1,1,3),(6,4,8,1,3),(7,3,5,1,3),
(8,2,2,2,3),(9,4,8,2,3),(10,5,6,2,3),
(11,1,3,1,4),(12,4,9,1,4),
(13,2,1,2,4),(14,4,9,2,4),
(15,1,1,1,5),(16,4,9,1,5),(17,3,5,1,5),
(18,2,2,2,5),(19,4,9,2,5),(20,5,6,2,5),
(21,1,3,3,5),(22,4,9,3,5),(23,5,7,3,5),
(24,1,1,1,6),(25,6,8,1,6),(26,6,11,1,6),(27,3,5,1,6),
(28,2,2,2,6),(29,6,9,2,6),(30,5,6,2,6),
(31,1,4,3,6),(32,6,10,3,6),(33,5,7,3,6),
(34,1,1,1,7),(35,6,8,1,7),(36,3,5,1,7),
(37,2,3,2,7),(38,6,9,2,7),(39,5,6,2,7),
(40,1,4,3,7),(41,4,10,3,7),(42,5,7,3,7);

-- 7.9. Оценки
INSERT INTO grade (student_id, teaching_id, assessment_type_id, grade_value, grade_date, comment) VALUES
-- Студент 1 (Алексеев) 
(1,1,1,5,'2023-12-15','Экзамен'),
(1,2,2,5,'2023-12-20','Зачёт'),
(1,3,1,5,'2024-05-20','Экзамен'),
(1,4,2,4,'2024-05-25','Зачёт'),
(1,5,1,5,'2024-12-15','Экзамен'),
(1,6,2,5,'2024-12-20','Зачёт'),
(1,11,1,5,'2025-05-15','Экзамен'),
(1,12,2,4,'2025-05-20','Зачёт'),
(1,15,1,5,'2025-12-15','Экзамен'),
(1,16,2,4,'2025-12-20','Зачёт'),
(1,24,1,5,'2026-05-15','Экзамен'),
(1,25,2,4,'2026-05-20','Зачёт'),
(1,34,1,5,'2026-10-15','Экзамен'),
(1,35,2,5,'2026-12-01','Зачёт'),
-- Студент 2 (Борисова)
(2,1,1,3,'2023-12-16','Экзамен'),
(2,3,1,4,'2024-05-21','Экзамен'),
(2,5,1,4,'2024-12-16','Экзамен'),
(2,7,2,5,'2024-12-22','Зачёт'),
(2,11,1,3,'2025-05-16','Экзамен'),
(2,15,1,4,'2025-12-16','Экзамен'),
(2,24,1,4,'2026-05-16','Экзамен'),
(2,34,1,2,'2026-10-16','Экзамен'),
-- Студент 3 (Волков) 
(3,1,1,5,'2023-12-17','Экзамен'),
(3,3,1,5,'2024-05-22','Экзамен'),
(3,4,2,2,'2024-05-27','Зачёт'),
(3,5,1,5,'2024-12-17','Экзамен'),
(3,7,2,2,'2024-12-23','Зачёт'),
(3,11,1,4,'2025-05-17','Экзамен'),
(3,15,1,5,'2025-12-17','Экзамен'),
(3,17,2,2,'2025-12-22','Зачёт'),
(3,24,1,5,'2026-05-17','Экзамен'),
(3,24,3,4,'2026-04-10','Контрольная'),
(3,34,1,5,'2026-10-17','Экзамен'),
-- Студент 4 (Григорьева)
(4,5,1,4,'2024-12-18','Экзамен'),
(4,7,2,4,'2024-12-24','Зачёт'),
(4,11,1,4,'2025-05-18','Экзамен'),
(4,15,1,4,'2025-12-18','Экзамен'),
(4,24,1,4,'2026-05-18','Экзамен'),
(4,34,1,4,'2026-10-18','Экзамен'),
-- Студент 5 (Иванов)
(5,15,1,3,'2025-12-19','Экзамен'),
(5,24,1,3,'2026-05-19','Экзамен'),
(5,34,1,2,'2026-10-19','Экзамен'),
-- Студент 6 (Дмитриев)
(6,8,1,4,'2024-12-18','Экзамен'),
(6,10,2,4,'2024-12-23','Зачёт'),
(6,13,1,3,'2025-05-18','Экзамен'),
(6,18,1,4,'2025-12-18','Экзамен'),
(6,28,1,3,'2026-05-18','Экзамен'),
(6,37,1,2,'2026-10-18','Экзамен'),
-- Студент 7 (Егорова) 
(7,8,1,5,'2024-12-19','Экзамен'),
(7,10,2,5,'2024-12-24','Зачёт'),
(7,13,1,5,'2025-05-19','Экзамен'),
(7,18,1,5,'2025-12-19','Экзамен'),
(7,18,3,5,'2025-11-20','Контрольная'),
(7,28,1,5,'2026-05-19','Экзамен'),
(7,37,1,5,'2026-10-19','Экзамен'),
-- Студент 8 (Жуков)
(8,8,1,3,'2024-12-20','Экзамен'),
(8,10,2,3,'2024-12-25','Зачёт'),
(8,13,1,3,'2025-05-20','Экзамен'),
(8,18,1,3,'2025-12-20','Экзамен'),
(8,28,1,3,'2026-05-20','Экзамен'),
(8,37,1,2,'2026-10-20','Экзамен'),
-- Студент 9 (Зимина)
(9,21,1,4,'2025-12-21','Экзамен'),
(9,23,2,4,'2025-12-26','Зачёт'),
(9,31,1,4,'2026-05-21','Экзамен'),
(9,33,2,4,'2026-05-26','Зачёт'),
(9,40,1,4,'2026-10-21','Экзамен'),
(9,42,2,4,'2026-12-02','Зачёт'),
-- Студент 10 (Кириллова)
(10,18,1,4,'2025-12-22','Экзамен'),
(10,28,1,4,'2026-05-22','Экзамен'),
(10,37,1,2,'2026-10-22','Экзамен'),
-- Студент 11 (Лебедев)
(11,18,1,3,'2025-12-23','Экзамен'),
(11,28,1,3,'2026-05-23','Экзамен'),
(11,37,1,2,'2026-10-23','Экзамен'),
-- Студент 12 (Морозова) 
(12,21,1,5,'2025-12-24','Экзамен'),
(12,31,1,5,'2026-05-24','Экзамен'),
(12,40,1,5,'2026-10-24','Экзамен');

-- =============================================================
-- 8. Проверки после загрузки
-- =============================================================

-- 8.1. Счётчики строк
SELECT 'subject_category' AS tbl, COUNT(*) AS n FROM subject_category
UNION ALL SELECT 'assessment_type',        COUNT(*) FROM assessment_type
UNION ALL SELECT 'academic_period',        COUNT(*) FROM academic_period
UNION ALL SELECT 'academic_group',         COUNT(*) FROM academic_group
UNION ALL SELECT 'student',                COUNT(*) FROM student
UNION ALL SELECT 'teacher',                COUNT(*) FROM teacher
UNION ALL SELECT 'subject',                COUNT(*) FROM subject
UNION ALL SELECT 'student_group_membership', COUNT(*) FROM student_group_membership
UNION ALL SELECT 'teaching_assignment',    COUNT(*) FROM teaching_assignment
UNION ALL SELECT 'grade',                  COUNT(*) FROM grade;

-- 8.2. Ровно один текущий период
SELECT COUNT(*) AS current_periods FROM academic_period WHERE is_current = TRUE;

USE university_db;

-- Проверка строк каждой таблицы
SELECT * FROM subject_category;
SELECT * FROM assessment_type;
SELECT * FROM academic_period;
SELECT * FROM academic_group;
SELECT * FROM student;
SELECT * FROM teacher;
SELECT * FROM subject;
SELECT * FROM student_group_membership;
SELECT * FROM teaching_assignment;
SELECT * FROM grade;

-- 1 запрос Список студентов по предмету subject_id = 1 (Математический анализ)
SELECT DISTINCT s.student_id, s.full_name, s.email, ag.group_name
FROM grade g
JOIN teaching_assignment ta ON ta.teaching_id = g.teaching_id
JOIN student s              ON s.student_id   = g.student_id
LEFT JOIN academic_group ag ON ag.group_id    = ta.group_id
WHERE ta.subject_id = 1
ORDER BY s.full_name;

-- 2 запрос Предметы преподавателя teacher_id = 1 (Петров)
SELECT DISTINCT sub.subject_id, sub.subject_name, sc.category_name,
       ap.academic_year, ap.semester_number, ag.group_name
FROM teaching_assignment ta
JOIN subject sub          ON sub.subject_id  = ta.subject_id
JOIN subject_category sc  ON sc.category_id  = sub.category_id
JOIN academic_period ap   ON ap.period_id    = ta.period_id
JOIN academic_group ag    ON ag.group_id     = ta.group_id
WHERE ta.teacher_id = 1
ORDER BY ap.academic_year DESC, ap.semester_number DESC, sub.subject_name;
-- 3 запрос Средний балл студента student_id = 5 (Иванов)
SELECT s.student_id, s.full_name,
       ROUND(AVG(g.grade_value), 2) AS avg_grade,
       COUNT(g.grade_id) AS total_grades,
       COUNT(DISTINCT ta.subject_id) AS subjects_count
FROM student s
LEFT JOIN grade g ON g.student_id = s.student_id
LEFT JOIN teaching_assignment ta ON ta.teaching_id = g.teaching_id
WHERE s.student_id = 5
GROUP BY s.student_id, s.full_name;
-- 4 запрос Рейтинг преподавателей по средней оценке
SELECT t.teacher_id, t.full_name,
       ROUND(AVG(g.grade_value), 2) AS avg_grade,
       COUNT(g.grade_id) AS grades_count,
       COUNT(DISTINCT ta.subject_id) AS subjects_count
FROM teacher t
JOIN teaching_assignment ta ON ta.teacher_id = t.teacher_id
JOIN grade g                ON g.teaching_id = ta.teaching_id
GROUP BY t.teacher_id, t.full_name
ORDER BY avg_grade DESC, grades_count DESC;
-- 5 запрос Преподаватели с > 3 предметами за последний год
SELECT t.teacher_id, t.full_name,
       COUNT(DISTINCT ta.subject_id) AS subjects_count
FROM teacher t
JOIN teaching_assignment ta ON ta.teacher_id = t.teacher_id
JOIN academic_period ap     ON ap.period_id  = ta.period_id
WHERE ap.start_date >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
GROUP BY t.teacher_id, t.full_name
HAVING COUNT(DISTINCT ta.subject_id) > 3
ORDER BY subjects_count DESC;
-- 6 запрос Математика > 4 и гуманитарные < 3
SELECT s.student_id, s.full_name,
    ROUND(AVG(CASE WHEN sc.category_name = 'Математический' THEN g.grade_value END), 2) AS math_avg,
    ROUND(AVG(CASE WHEN sc.category_name = 'Гуманитарный'   THEN g.grade_value END), 2) AS hum_avg
FROM student s
JOIN grade g              ON g.student_id  = s.student_id
JOIN teaching_assignment ta ON ta.teaching_id = g.teaching_id
JOIN subject sub          ON sub.subject_id = ta.subject_id
JOIN subject_category sc  ON sc.category_id = sub.category_id
GROUP BY s.student_id, s.full_name
HAVING math_avg > 4 AND hum_avg < 3
ORDER BY math_avg DESC;
-- 7 запрос Предметы с наибольшим числом двоек в текущем семестре
SELECT sub.subject_id, sub.subject_name, COUNT(*) AS twos_count
FROM grade g
JOIN teaching_assignment ta ON ta.teaching_id = g.teaching_id
JOIN subject sub            ON sub.subject_id  = ta.subject_id
JOIN academic_period ap     ON ap.period_id    = ta.period_id
WHERE ap.is_current = TRUE AND g.grade_value = 2
GROUP BY sub.subject_id, sub.subject_name
ORDER BY twos_count DESC;
-- 8 запрос Студенты со всеми экзаменами на 5 и их преподаватели
WITH all_excellent AS (
    SELECT g.student_id
    FROM grade g
    JOIN assessment_type a ON a.assessment_type_id = g.assessment_type_id
    WHERE a.is_exam = TRUE
    GROUP BY g.student_id
    HAVING MIN(g.grade_value) = 5
)
SELECT DISTINCT s.student_id, s.full_name AS student_name,
       sub.subject_name, t.full_name AS teacher_name
FROM all_excellent ae
JOIN student s              ON s.student_id  = ae.student_id
JOIN grade g                ON g.student_id  = ae.student_id
JOIN assessment_type a      ON a.assessment_type_id = g.assessment_type_id AND a.is_exam = TRUE
JOIN teaching_assignment ta ON ta.teaching_id = g.teaching_id
JOIN subject sub            ON sub.subject_id  = ta.subject_id
JOIN teacher t              ON t.teacher_id    = ta.teacher_id
ORDER BY s.full_name, sub.subject_name;
-- 9 запрос Изменение среднего балла студента 1 по годам обучения
WITH per_year AS (
    SELECT s.student_id, s.full_name,
           (ap.academic_year - s.enrollment_year + 1) AS year_of_study,
           AVG(g.grade_value) AS avg_grade
    FROM student s
    JOIN grade g                ON g.student_id  = s.student_id
    JOIN teaching_assignment ta ON ta.teaching_id = g.teaching_id
    JOIN academic_period ap     ON ap.period_id   = ta.period_id
    WHERE s.student_id = 1
    GROUP BY s.student_id, s.full_name, year_of_study
)
SELECT student_id, full_name, year_of_study,
       ROUND(avg_grade, 2) AS avg_grade,
       ROUND(avg_grade - LAG(avg_grade) OVER (
             PARTITION BY student_id ORDER BY year_of_study), 2) AS delta
FROM per_year
ORDER BY year_of_study;
-- 10 запрос Группы со средним баллом выше среднего по аналогичным предметам
WITH group_category_avg AS (
    SELECT ag.group_id, ag.group_name, sc.category_id, sc.category_name,
           AVG(g.grade_value) AS group_avg
    FROM grade g
    JOIN teaching_assignment ta ON ta.teaching_id = g.teaching_id
    JOIN academic_group ag      ON ag.group_id    = ta.group_id
    JOIN subject sub            ON sub.subject_id = ta.subject_id
    JOIN subject_category sc    ON sc.category_id = sub.category_id
    GROUP BY ag.group_id, ag.group_name, sc.category_id, sc.category_name
),
category_overall_avg AS (
    SELECT category_id, AVG(group_avg) AS overall_avg
    FROM group_category_avg
    GROUP BY category_id
)
SELECT gca.category_name, gca.group_name,
       ROUND(gca.group_avg, 2) AS group_avg,
       ROUND(coa.overall_avg, 2) AS overall_avg,
       ROUND(gca.group_avg - coa.overall_avg, 2) AS delta
FROM group_category_avg gca
JOIN category_overall_avg coa ON coa.category_id = gca.category_id
WHERE gca.group_avg > coa.overall_avg
ORDER BY gca.category_name, delta DESC;
-- 11 запрос Вставка нового студента
INSERT INTO student (full_name, birth_date, email, phone, enrollment_year, status)
VALUES ('Новиков Николай Николаевич', '2007-02-20',
        'novikov@example.com', '+7 999 300-00-01', 2025, 'active');
-- 12 запрос Обновление контактов преподавателя
По teacher_id:
UPDATE teacher
SET email = 'smirnova.new@example.com',
    phone = '+7 999 200-99-05'
WHERE teacher_id = 5;
-- 13 запрос Удаление предмета с учётом зависимостей
DELIMITER $$
CREATE PROCEDURE delete_or_deactivate_subject(IN p_subject_id INT)
BEGIN
    DECLARE v_assignments INT DEFAULT 0;
    DECLARE v_grades      INT DEFAULT 0;

    SELECT COUNT(*) INTO v_assignments
    FROM teaching_assignment WHERE subject_id = p_subject_id;

    SELECT COUNT(*) INTO v_grades
    FROM grade g
    JOIN teaching_assignment ta ON ta.teaching_id = g.teaching_id
    WHERE ta.subject_id = p_subject_id;

    IF v_assignments = 0 THEN
        DELETE FROM subject WHERE subject_id = p_subject_id;
    ELSEIF v_grades = 0 THEN
        DELETE FROM teaching_assignment WHERE subject_id = p_subject_id;
        DELETE FROM subject WHERE subject_id = p_subject_id;
    ELSE
        UPDATE subject SET is_active = FALSE WHERE subject_id = p_subject_id;
    END IF;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'subject not found or nothing changed';
    END IF;
END$$
DELIMITER ;
-- 14 запрос Вставка новой оценки
INSERT INTO grade (student_id, teaching_id, assessment_type_id,
                   grade_value, grade_date, comment)
VALUES (10, 38, 1, 4, '2026-12-01', 'Новый экзамен по БД');
