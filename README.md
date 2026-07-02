# University Database Normalization Assignment

## Task 1.1 – Normalization

### Original Relation

```
StudentRecords(
student_id,
student_name,
department,
advisor_name,
advisor_email,
course_code,
course_name,
instructor_name,
instructor_email,
enrollment_year,
marks_obtained
)
```

Primary Key:

```
(student_id, course_code)
```

Functional Dependencies:

```
student_id → student_name, department, advisor_name

advisor_name → advisor_email

course_code → course_name, instructor_name

instructor_name → instructor_email

(student_id, course_code) → enrollment_year, marks_obtained
```

---

## Partial Dependencies

Because the primary key is composite (student_id, course_code):

### Dependent only on student_id

* student_name
* department
* advisor_name

These are partial dependencies.

### Dependent only on course_code

* course_name
* instructor_name

These are also partial dependencies.

---

## Transitive Dependencies

```
student_id
      ↓
advisor_name
      ↓
advisor_email
```

and

```
course_code
      ↓
instructor_name
      ↓
instructor_email
```

These are transitive dependencies.

---

## BCNF Decomposition

### Advisors

```
Advisors
---------
advisor_id (PK)
advisor_name
advisor_email
```

Removes duplicate advisor information.

---

### Instructors

```
Instructors
------------
instructor_id (PK)
instructor_name
instructor_email
```

Removes duplicate instructor information.

---

### Courses

```
Courses
--------
course_code (PK)
course_name
instructor_id (FK)
```

Resolves:

```
course_code → course_name
course_code → instructor
```

---

### Students

```
Students
---------
student_id (PK)
student_name
department
advisor_id (FK)
```

Stores each student exactly once.

---

### Enrollments

```
Enrollments
------------
student_id (FK)
course_code (FK)
enrollment_year
marks_obtained

PK(student_id, course_code)
```

Contains only enrollment-specific data.

This decomposition satisfies BCNF because every determinant is a candidate key.

---

## Integrity Constraints

### Entity Integrity

Satisfied.

Every table has a primary key.

---

### Referential Integrity

Satisfied.

Foreign keys:

* Students → Advisors
* Courses → Instructors
* Enrollments → Students
* Enrollments → Courses

prevent orphan records.

---

### Domain Integrity

Satisfied.

Appropriate SQL data types are used:

* INT
* VARCHAR
* DECIMAL
* CHECK constraints for marks

---

### User-defined Integrity

Satisfied.

Business rules include:

* Marks between 0 and 100.
* Advisor email should be unique.
* Instructor email should be unique.

---

## Design Decisions

* Integer IDs are used for advisors and instructors.
* Course code is used as the course primary key.
* Marks are stored as DECIMAL(5,2).
* Enrollment year defaults to 2026.
* Foreign keys maintain referential integrity.
* CHECK constraints ensure valid marks.

---

## Transaction Analysis

### Transfer Transaction

A transaction deletes an old enrollment and inserts a new one.

If insertion fails:

```
ROLLBACK;
```

Otherwise:

```
COMMIT;
```

This guarantees atomicity.

---

### Non-repeatable Read

Occurs when a transaction reads the same row twice and another committed transaction modifies it between reads.

Minimum isolation level preventing it:

```
REPEATABLE READ
```

---

### Write Skew

Two concurrent transactions both observe available capacity and each inserts a new enrollment.

Minimum isolation level preventing it:

```
SERIALIZABLE
```

---

### MVCC Behaviour

Under MVCC, a reporting transaction reads from a consistent snapshot.

Even if another transaction updates a student's marks and commits, the reporting transaction continues seeing the original version until it completes.

Isolation level providing this guarantee:

```
REPEATABLE READ
```

Trade-off:

* Higher storage usage for row versions.
* Longer-running transactions may reduce concurrency.
* Increased overhead compared to READ COMMITTED.
