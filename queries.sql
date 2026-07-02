```sql
/* ===========================
Task 1.3
=========================== */

-- Advisors
INSERT INTO Advisors VALUES
(1,'Dr. Smith','smith@university.edu'),
(2,'Dr. Brown','brown@university.edu');

-- Instructors
INSERT INTO Instructors VALUES
(1,'Prof. Allen','allen@university.edu'),
(2,'Prof. White','white@university.edu');

-- Students
INSERT INTO Students VALUES
(101,'Alice','Computer Science',1),
(102,'Bob','Computer Science',2),
(103,'Charlie','Mathematics',1);

-- Courses
INSERT INTO Courses VALUES
('CS101','Database Systems',1),
('CS202','Operating Systems',2);

-- Enrollments
INSERT INTO Enrollments VALUES
(101,'CS101',2024,80),
(102,'CS101',2024,62),
(103,'CS202',2025,30);

-- Update instructor email
UPDATE Instructors
SET instructor_email='allen_new@university.edu'
WHERE instructor_id=1;

-- Delete failed enrollments
DELETE FROM Enrollments
WHERE marks_obtained < 35;

-- Delete all rows from old flat table

/*
DELETE is safer because it participates in transactions.

MySQL:
TRUNCATE performs an implicit commit.

PostgreSQL:
TRUNCATE is transactional.

DELETE is therefore the safest cross-database option.
*/

DELETE FROM StudentRecords;

/* ===========================
Task 1.4
=========================== */

-- a

SELECT s.student_name,
       c.course_name
FROM Students s
JOIN Enrollments e
ON s.student_id=e.student_id
JOIN Courses c
ON e.course_code=c.course_code
WHERE c.course_code IN ('CS101','CS202','CS303');

-- b

SELECT s.student_name,
       e.marks_obtained
FROM Students s
JOIN Advisors a
ON s.advisor_id=a.advisor_id
JOIN Enrollments e
ON s.student_id=e.student_id
WHERE e.marks_obtained
BETWEEN 60 AND 85
AND a.advisor_email IS NOT NULL;

-- c

SELECT department,
AVG(e.marks_obtained) AS average_marks,
MIN(e.marks_obtained) AS minimum_marks,
MAX(e.marks_obtained) AS maximum_marks

FROM Students s
JOIN Enrollments e
ON s.student_id=e.student_id

GROUP BY department

HAVING AVG(e.marks_obtained)>55;

-- d INNER JOIN

SELECT
s.student_name,
c.course_name,
e.marks_obtained

FROM Students s

INNER JOIN Enrollments e
ON s.student_id=e.student_id

INNER JOIN Courses c
ON e.course_code=c.course_code;

-- LEFT JOIN

SELECT
s.student_name,
c.course_name

FROM Students s

LEFT JOIN Enrollments e
ON s.student_id=e.student_id

LEFT JOIN Courses c
ON e.course_code=c.course_code;

-- e

SELECT
student_name,
marks_obtained

FROM Students s

JOIN Enrollments e
ON s.student_id=e.student_id

WHERE marks_obtained >
(
SELECT AVG(e2.marks_obtained)

FROM Students s2
JOIN Enrollments e2
ON s2.student_id=e2.student_id

WHERE s2.department=s.department
);

-- f

SELECT student_id

FROM Enrollments
WHERE enrollment_year=2024

EXCEPT

SELECT student_id

FROM Enrollments
WHERE enrollment_year=2025;

-- g

SELECT
s.student_name,
s.department,
e.marks_obtained

FROM Students s
JOIN Enrollments e
ON s.student_id=e.student_id

WHERE 1 =
(
SELECT COUNT(DISTINCT e2.marks_obtained)

FROM Students s2
JOIN Enrollments e2
ON s2.student_id=e2.student_id

WHERE s2.department=s.department
AND e2.marks_obtained > e.marks_obtained
);

-- h

SELECT
department,
student_name,
marks_obtained,

ROW_NUMBER() OVER(
PARTITION BY department
ORDER BY marks_obtained DESC
) AS row_number,

RANK() OVER(
PARTITION BY department
ORDER BY marks_obtained DESC
) AS rank_value,

DENSE_RANK() OVER(
PARTITION BY department
ORDER BY marks_obtained DESC
) AS dense_rank_value

FROM Students s
JOIN Enrollments e
ON s.student_id=e.student_id;

/* ===========================
Task 1.5
=========================== */

-- a

BEGIN;

DELETE FROM Enrollments
WHERE student_id=101
AND course_code='CS101';

INSERT INTO Enrollments
VALUES
(101,'CS404',2026,0);

COMMIT;

/*
If INSERT fails:

ROLLBACK;
*/

-- b

-- Anomaly:
-- Non-repeatable Read

-- Isolation Level:
-- REPEATABLE READ

-- c

-- Anomaly:
-- Write Skew

-- Isolation Level:
-- SERIALIZABLE

-- d

-- Under MVCC, a transaction sees the snapshot that existed
-- when it started. Even if another transaction commits an update,
-- the reporting transaction continues to read the original version
-- of the row under REPEATABLE READ.

-- Trade-off:
-- Higher storage overhead and reduced concurrency compared to
-- READ COMMITTED.
```
