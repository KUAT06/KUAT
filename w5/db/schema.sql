-- Колледждің электронды журналы. ДҚБЖ: SQLite
-- Іске қосу: sqlite3 diploma.db < db/schema.sql
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS attendance;
DROP TABLE IF EXISTS grades;
DROP TABLE IF EXISTS lessons;
DROP TABLE IF EXISTS teaching_assignments;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS teachers;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS student_groups;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;

CREATE TABLE roles (
    id   INTEGER PRIMARY KEY,
    name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE users (
    id            INTEGER PRIMARY KEY,
    role_id       INTEGER NOT NULL,
    login         VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(100),
    created_at    DATE NOT NULL,
    FOREIGN KEY (role_id) REFERENCES roles(id)
);

CREATE TABLE student_groups (
    id         INTEGER PRIMARY KEY,
    name       VARCHAR(20) NOT NULL UNIQUE,
    course     INTEGER NOT NULL CHECK (course BETWEEN 1 AND 4),
    start_year INTEGER NOT NULL
);

CREATE TABLE students (
    id         INTEGER PRIMARY KEY,
    user_id    INTEGER NOT NULL UNIQUE,      -- 1:1 users
    group_id   INTEGER NOT NULL,
    birth_date DATE,
    FOREIGN KEY (user_id)  REFERENCES users(id),
    FOREIGN KEY (group_id) REFERENCES student_groups(id)
);

CREATE TABLE teachers (
    id         INTEGER PRIMARY KEY,
    user_id    INTEGER NOT NULL UNIQUE,      -- 1:1 users
    department VARCHAR(100) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE subjects (
    id    INTEGER PRIMARY KEY,
    name  VARCHAR(100) NOT NULL UNIQUE,
    hours INTEGER NOT NULL CHECK (hours > 0)
);

-- M:N: топ <-> пән (қай оқытушы өткізеді)
CREATE TABLE teaching_assignments (
    id         INTEGER PRIMARY KEY,
    group_id   INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    teacher_id INTEGER NOT NULL,
    UNIQUE (group_id, subject_id),
    FOREIGN KEY (group_id)   REFERENCES student_groups(id),
    FOREIGN KEY (subject_id) REFERENCES subjects(id),
    FOREIGN KEY (teacher_id) REFERENCES teachers(id)
);

CREATE TABLE lessons (
    id            INTEGER PRIMARY KEY,
    assignment_id INTEGER NOT NULL,
    lesson_date   DATE NOT NULL,
    topic         VARCHAR(200) NOT NULL,
    FOREIGN KEY (assignment_id) REFERENCES teaching_assignments(id)
);

CREATE TABLE grades (
    id         INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL,
    lesson_id  INTEGER NOT NULL,
    value      INTEGER NOT NULL CHECK (value BETWEEN 0 AND 100),
    comment    VARCHAR(200),
    created_at DATE NOT NULL,
    UNIQUE (student_id, lesson_id),
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (lesson_id)  REFERENCES lessons(id)
);

CREATE TABLE attendance (
    id         INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL,
    lesson_id  INTEGER NOT NULL,
    status     VARCHAR(10) NOT NULL CHECK (status IN ('present','absent','late','excused')),
    UNIQUE (student_id, lesson_id),
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (lesson_id)  REFERENCES lessons(id)
);

-- ===== Тест деректер =====
INSERT INTO roles (id, name) VALUES
 (1,'admin'),(2,'teacher'),(3,'student'),(4,'parent'),(5,'auditor');

INSERT INTO users (id, role_id, login, password_hash, full_name, email, created_at) VALUES
 (1, 1,'admin',   'hash_a1','Әкімшілік Админов','admin@college.kz','2026-09-01'),
 (2, 2,'t.nurlan','hash_t1','Нұрлан Ахметов',    'nurlan@college.kz','2026-09-01'),
 (3, 2,'t.aigul', 'hash_t2','Айгүл Серікова',    'aigul@college.kz', '2026-09-01'),
 (4, 2,'t.marat', 'hash_t3','Марат Қасымов',     'marat@college.kz', '2026-09-01'),
 (5, 2,'t.dina',  'hash_t4','Дина Беков',        'dina@college.kz',  '2026-09-01'),
 (6, 2,'t.erlan', 'hash_t5','Ерлан Оспанов',     'erlan@college.kz', '2026-09-01'),
 (7, 3,'s.aliya', 'hash_s1','Алия Нұрсұлтанова', 'aliya@mail.kz',    '2026-09-01'),
 (8, 3,'s.bekzat','hash_s2','Бекзат Мұратов',    'bekzat@mail.kz',   '2026-09-01'),
 (9, 3,'s.dana',  'hash_s3','Дана Жақсыбекова',  'dana@mail.kz',     '2026-09-01'),
 (10,3,'s.erkin', 'hash_s4','Еркін Танатаров',   'erkin@mail.kz',    '2026-09-01'),
 (11,3,'s.farida','hash_s5','Фарида Омарова',    'farida@mail.kz',   '2026-09-01'),
 (12,3,'s.gani',  'hash_s6','Ғани Сәрсенов',     'gani@mail.kz',     '2026-09-01');

INSERT INTO student_groups (id, name, course, start_year) VALUES
 (1,'ИС-21',3,2023),(2,'ИС-22',2,2024),(3,'ПО-23',1,2025),
 (4,'ВТ-20',4,2022),(5,'ИС-24',1,2025);

INSERT INTO students (id, user_id, group_id, birth_date) VALUES
 (1, 7,1,'2006-03-14'),(2, 8,1,'2006-07-21'),(3, 9,1,'2005-11-02'),
 (4,10,2,'2007-01-30'),(5,11,2,'2007-05-18'),(6,12,3,'2008-09-09');

INSERT INTO teachers (id, user_id, department) VALUES
 (1,2,'Бағдарламалау'),(2,3,'Деректер қорлары'),(3,4,'Математика'),
 (4,5,'Ағылшын тілі'),(5,6,'Желілер');

INSERT INTO subjects (id, name, hours) VALUES
 (1,'Бағдарламалау негіздері',120),(2,'Деректер қорлары',96),
 (3,'Математика',80),(4,'Ағылшын тілі',72),(5,'Компьютерлік желілер',90);

INSERT INTO teaching_assignments (id, group_id, subject_id, teacher_id) VALUES
 (1,1,1,1),(2,1,2,2),(3,1,3,3),(4,2,1,1),(5,2,4,4),(6,3,5,5);

INSERT INTO lessons (id, assignment_id, lesson_date, topic) VALUES
 (1,1,'2026-11-02','Циклдер'),
 (2,1,'2026-11-09','Массивтер'),
 (3,2,'2026-11-03','SQL: SELECT'),
 (4,2,'2026-11-10','SQL: JOIN'),
 (5,3,'2026-11-04','Матрицалар'),
 (6,4,'2026-11-05','Функциялар'),
 (7,5,'2026-11-06','Present Simple'),
 (8,6,'2026-11-07','OSI моделі');

INSERT INTO grades (id, student_id, lesson_id, value, comment, created_at) VALUES
 (1,1,1,90,'Жақсы','2026-11-02'),(2,2,1,75,NULL,'2026-11-02'),
 (3,3,1,60,'Қайта тапсыру','2026-11-02'),(4,1,2,95,NULL,'2026-11-09'),
 (5,2,2,82,NULL,'2026-11-09'),(6,1,3,88,NULL,'2026-11-03'),
 (7,2,3,70,NULL,'2026-11-03'),(8,3,3,55,NULL,'2026-11-03'),
 (9,1,4,92,NULL,'2026-11-10'),(10,3,4,65,NULL,'2026-11-10'),
 (11,1,5,85,NULL,'2026-11-04'),(12,2,5,78,NULL,'2026-11-04'),
 (13,4,6,80,NULL,'2026-11-05'),(14,5,6,91,NULL,'2026-11-05'),
 (15,4,7,73,NULL,'2026-11-06'),(16,5,7,89,NULL,'2026-11-06'),
 (17,6,8,77,NULL,'2026-11-07');

INSERT INTO attendance (id, student_id, lesson_id, status) VALUES
 (1,1,1,'present'),(2,2,1,'present'),(3,3,1,'absent'),
 (4,1,2,'present'),(5,2,2,'late'),(6,3,2,'absent'),
 (7,1,3,'present'),(8,2,3,'present'),(9,3,3,'excused'),
 (10,4,6,'present'),(11,5,6,'present'),(12,4,7,'late'),
 (13,5,7,'present'),(14,6,8,'present');
