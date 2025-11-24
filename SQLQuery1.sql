CREATE DATABASE ForTaskDb

USE ForTaskDb

--TASK 1

CREATE TABLE Student
(
    StudentID INT PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Age INT CHECK(Age > 0),
    Email NVARCHAR(100) UNIQUE,
    Password NVARCHAR(100)
);


CREATE TABLE StudentMarks
(
    MarkID INT PRIMARY KEY,
    StudentID INT NOT NULL,
    SubjectName NVARCHAR(50),
    Mark INT CHECK(Mark BETWEEN 0 AND 100),
    ExamDate DATE,
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID)
);

CREATE VIEW vw_StudentMarks
AS
SELECT 
    StudentID,
    SubjectName,
    Mark
FROM StudentMarks
WHERE Mark > 60;


SELECT * FROM vw_StudentMarks;

CREATE VIEW vw_StudentFullInfo
AS
SELECT
    s.FullName,
    s.Age,
    sm.SubjectName,
    sm.Mark
FROM Student s
JOIN StudentMarks sm
    ON s.StudentID = sm.StudentID
WHERE sm.Mark >= 80;


--TASK 2
CREATE PROCEDURE st_RegisterStudent
    @id INT,
    @fullname NVARCHAR(100),
    @age INT,
    @email NVARCHAR(100),
    @password NVARCHAR(100)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Student WHERE Email = @email)
    BEGIN
        PRINT 'Bu email artıq qeydiyyatdan keçib!';
        RETURN;
    END

    INSERT INTO Student (StudentID, FullName, Age, Email, Password)
    VALUES (@id, @fullname, @age, @email, @password);

    SELECT * FROM Student;
END;

CREATE TRIGGER trg_LogNameChanges
ON Student
FOR UPDATE
AS
BEGIN
    IF UPDATE(FullName)
    BEGIN
        INSERT INTO StudentLogs (StudentID, OldName, NewName, LogDate)
        SELECT
            d.StudentID,
            d.FullName AS OldName,
            i.FullName AS NewName,
            GETDATE()
        FROM deleted d
        JOIN inserted i ON d.StudentID = i.StudentID;
    END
END;

