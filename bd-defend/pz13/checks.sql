\echo ==== ЗАДАНИЕ 3. Роли ====
SELECT rolname, rolsuper, rolcreatedb, rolcreaterole, rolcanlogin
FROM pg_roles WHERE rolname NOT LIKE 'pg\_%' ORDER BY rolname;

\echo ==== Проверка привилегий has_table_privilege ====
SELECT has_table_privilege('student_user', 'students', 'SELECT') AS student_read_students,
       has_table_privilege('student_user', 'grades', 'INSERT') AS student_insert_grades,
       has_table_privilege('teacher_user', 'grades', 'UPDATE') AS teacher_update_grades,
       has_table_privilege('teacher_user', 'payments', 'SELECT') AS teacher_read_payments,
       has_table_privilege('accountant_user', 'payments', 'UPDATE') AS accountant_update_payments,
       has_table_privilege('accountant_user', 'grades', 'SELECT') AS accountant_read_grades,
       has_table_privilege('auditor_user', 'payments', 'SELECT') AS auditor_read_payments,
       has_table_privilege('auditor_user', 'payments', 'DELETE') AS auditor_delete_payments;

\echo ==== Привилегии по таблицам ====
\dp students
\dp grades
\dp payments
\dp users

\echo ==== Преподаватель: вся таблица students запрещена (столбцы phone/email) ====
SET ROLE teacher01;
SELECT * FROM students;
\echo ==== Преподаватель: только ФИО и группа, RLS только своя группа IT-101 ====
SELECT id, full_name, group_name FROM students;
\echo ==== Преподаватель: свои оценки ====
SELECT * FROM grades;
\echo ==== Преподаватель: попытка поставить оценку от чужого имени ====
INSERT INTO grades (student_id, subject, grade, teacher_username) VALUES (2, 'Базы данных', 5, 'teacher02');
\echo ==== Преподаватель: payments запрещена ====
SELECT * FROM payments;
RESET ROLE;

\echo ==== teacher02: группы IT-102, IT-103 ====
SET ROLE teacher02;
SELECT id, full_name, group_name FROM students;
RESET ROLE;

\echo ==== Студент: SELECT разрешён, но RLS не даёт чужих строк (student_user не сопоставлен) ====
SET ROLE student_user;
SELECT * FROM students;
RESET ROLE;

\echo ==== Бухгалтер: payments да, grades нет ====
SET ROLE accountant_user;
SELECT * FROM payments;
SELECT * FROM grades;
RESET ROLE;

\echo ==== Аудитор: читает всё, хэши паролей недоступны ====
SET ROLE auditor_user;
SELECT id, username, role FROM users;
SELECT * FROM users;
DELETE FROM payments;
RESET ROLE;

\echo ==== ЗАДАНИЕ 9. Параметры журналирования ====
SHOW logging_collector;
SHOW log_connections;
SHOW log_disconnections;
SHOW log_statement;
SHOW log_line_prefix;

\echo ==== Текущие подключения ====
SELECT usename, datname, client_addr, state, COUNT(*) AS connection_count
FROM pg_stat_activity
GROUP BY usename, datname, client_addr, state
ORDER BY connection_count DESC;

\echo ==== Тестовое изменение данных для журнала (log_statement=mod) ====
UPDATE payments SET amount = amount WHERE id = 1;
