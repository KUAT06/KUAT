-- Прецедент: Топтың бағаларын көру (оқытушы)
SELECT s.id, u.full_name, g.value, sub.name AS subject, l.lesson_date
FROM grades g
JOIN students s ON s.id = g.student_id
JOIN users u    ON u.id = s.user_id
JOIN lessons l  ON l.id = g.lesson_id
JOIN teaching_assignments ta ON ta.id = l.assignment_id
JOIN subjects sub ON sub.id = ta.subject_id
WHERE s.group_id = 1
ORDER BY l.lesson_date, u.full_name;

-- Прецедент: Студенттің өз бағаларын көру (студент)
SELECT sub.name AS subject, l.lesson_date, g.value
FROM grades g
JOIN lessons l ON l.id = g.lesson_id
JOIN teaching_assignments ta ON ta.id = l.assignment_id
JOIN subjects sub ON sub.id = ta.subject_id
WHERE g.student_id = 1
ORDER BY l.lesson_date;

-- Прецедент: Пән бойынша орташа баға есебі (әкімші / оқытушы)
SELECT sub.name AS subject, ROUND(AVG(g.value),1) AS avg_grade, COUNT(*) AS grades_count
FROM grades g
JOIN lessons l ON l.id = g.lesson_id
JOIN teaching_assignments ta ON ta.id = l.assignment_id
JOIN subjects sub ON sub.id = ta.subject_id
GROUP BY sub.id, sub.name
ORDER BY avg_grade DESC;

-- Прецедент: Сабаққа қатысуды белгілеу — сабақ тізімі (оқытушы)
SELECT u.full_name, COALESCE(a.status,'белгіленбеген') AS status
FROM lessons l
JOIN teaching_assignments ta ON ta.id = l.assignment_id
JOIN students s ON s.group_id = ta.group_id
JOIN users u ON u.id = s.user_id
LEFT JOIN attendance a ON a.lesson_id = l.id AND a.student_id = s.id
WHERE l.id = 2
ORDER BY u.full_name;

-- Прецедент: Көп сабақ жібергендерді анықтау (әкімші)
SELECT u.full_name, sg.name AS group_name, COUNT(*) AS absences
FROM attendance a
JOIN students s ON s.id = a.student_id
JOIN users u ON u.id = s.user_id
JOIN student_groups sg ON sg.id = s.group_id
WHERE a.status = 'absent'
GROUP BY s.id, u.full_name, sg.name
HAVING COUNT(*) >= 2;

-- Прецедент: Баға қою (оқытушы)
INSERT INTO grades (student_id, lesson_id, value, comment, created_at)
VALUES (3, 5, 70, 'Жақсарды', '2026-11-04');
