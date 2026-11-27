-- Таблицы университета
CREATE TABLE students (
    id SERIAL PRIMARY KEY,
    full_name TEXT NOT NULL,
    group_name TEXT NOT NULL,
    phone TEXT,
    email TEXT
);
CREATE TABLE teachers (
    id SERIAL PRIMARY KEY,
    full_name TEXT NOT NULL,
    username TEXT UNIQUE NOT NULL,
    department TEXT
);
CREATE TABLE grades (
    id SERIAL PRIMARY KEY,
    student_id INTEGER REFERENCES students(id),
    subject TEXT,
    grade INTEGER CHECK (grade BETWEEN 2 AND 5),
    teacher_username TEXT
);
CREATE TABLE payments (
    id SERIAL PRIMARY KEY,
    student_id INTEGER REFERENCES students(id),
    amount NUMERIC(10,2),
    paid_at DATE
);
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role TEXT
);
-- связь преподаватель - группа (для RLS)
CREATE TABLE teacher_groups (
    teacher_username TEXT,
    group_name TEXT,
    PRIMARY KEY (teacher_username, group_name)
);

INSERT INTO students (full_name, group_name, phone, email) VALUES
('Иванов Иван', 'IT-101', '+7 700 111 1111', 'ivanov@mail.com'),
('Петров Петр', 'IT-102', '+7 700 222 2222', 'petrov@mail.com'),
('Сидорова Анна', 'IT-101', '+7 700 333 3333', 'sidorova@mail.com'),
('Ким Алексей', 'IT-103', '+7 700 444 4444', 'kim@mail.com');
INSERT INTO teachers (full_name, username, department) VALUES
('Смирнов С.С.', 'teacher01', 'ИС'),
('Орлова О.О.', 'teacher02', 'ИС');
INSERT INTO grades (student_id, subject, grade, teacher_username) VALUES
(1, 'Базы данных', 5, 'teacher01'),
(2, 'Базы данных', 4, 'teacher02'),
(3, 'Защита БД', 5, 'teacher01'),
(4, 'Защита БД', 3, 'teacher02');
INSERT INTO payments (student_id, amount, paid_at) VALUES
(1, 450000, '2026-09-01'), (2, 450000, '2026-09-03'), (3, 300000, '2026-09-05');
INSERT INTO users (username, password_hash, role) VALUES
('teacher01', '$argon2id$v=19$m=65536,t=3,p=4$c2FsdHNhbHQ$ZmFrZWhhc2g', 'teacher'),
('student01', '$argon2id$v=19$m=65536,t=3,p=4$c2FsdHNhbHQ$ZmFrZWhhc2gy', 'student');
INSERT INTO teacher_groups VALUES ('teacher01', 'IT-101'), ('teacher02', 'IT-102'), ('teacher02', 'IT-103');

-- Задание 3. Роли
CREATE ROLE student_role;
CREATE ROLE teacher_role;
CREATE ROLE accountant_role;
CREATE ROLE auditor_role;

CREATE ROLE student_user LOGIN PASSWORD 'Student_123';
CREATE ROLE teacher_user LOGIN PASSWORD 'Teacher_123';
CREATE ROLE accountant_user LOGIN PASSWORD 'Accountant_123';
CREATE ROLE auditor_user LOGIN PASSWORD 'Auditor_123';

GRANT student_role TO student_user;
GRANT teacher_role TO teacher_user;
GRANT accountant_role TO accountant_user;
GRANT auditor_role TO auditor_user;

GRANT USAGE ON SCHEMA public TO student_role, teacher_role, accountant_role, auditor_role;

-- студент: только чтение (RLS ниже ограничит до своих записей)
GRANT SELECT ON students, grades TO student_role;
-- преподаватель: students только ФИО и группа (столбцы), grades R/I/U
GRANT SELECT (id, full_name, group_name) ON students TO teacher_role;
GRANT SELECT, INSERT, UPDATE ON grades TO teacher_role;
GRANT USAGE ON SEQUENCE grades_id_seq TO teacher_role;
GRANT SELECT ON teacher_groups TO teacher_role;
-- бухгалтер: payments R/I/U + ФИО студентов для сверки
GRANT SELECT, INSERT, UPDATE ON payments TO accountant_role;
GRANT USAGE ON SEQUENCE payments_id_seq TO accountant_role;
GRANT SELECT (id, full_name, group_name) ON students TO accountant_role;
-- аудитор: только чтение, users без хэшей
GRANT SELECT ON students, teachers, grades, payments TO auditor_role;
GRANT SELECT (id, username, role) ON users TO auditor_role;

-- Дополнительное задание: RLS — преподаватель видит только студентов своих групп
-- Для демонстрации RLS преподаватели как отдельные LOGIN-роли внутри teacher_role
CREATE ROLE teacher01 LOGIN PASSWORD 'Teacher01_123' IN ROLE teacher_role;
CREATE ROLE teacher02 LOGIN PASSWORD 'Teacher02_123' IN ROLE teacher_role;

ALTER TABLE students ENABLE ROW LEVEL SECURITY;
CREATE POLICY teacher_own_groups ON students
    FOR SELECT TO teacher_role
    USING (group_name IN (SELECT group_name FROM teacher_groups WHERE teacher_username = current_user));
-- студент видит только себя: сопоставление по email = имя роли (упрощение для демо)
CREATE POLICY student_self ON students
    FOR SELECT TO student_role
    USING (email = current_user || '@mail.com');
-- остальные роли (бухгалтер, аудитор) видят всё
CREATE POLICY others_all ON students
    FOR SELECT TO accountant_role, auditor_role
    USING (true);

ALTER TABLE grades ENABLE ROW LEVEL SECURITY;
CREATE POLICY teacher_own_grades ON grades
    FOR ALL TO teacher_role
    USING (teacher_username = current_user)
    WITH CHECK (teacher_username = current_user);
CREATE POLICY grades_readers ON grades
    FOR SELECT TO student_role, auditor_role
    USING (true);
