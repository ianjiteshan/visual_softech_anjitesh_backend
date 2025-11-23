-- Database: StudentManagementSystem
-- Note: This script assumes the database 'StudentManagementSystem' already exists.
-- If not, uncomment the following lines:
-- CREATE DATABASE StudentManagementSystem;
-- GO
-- USE StudentManagementSystem;
-- GO

-- 1. state_name table
CREATE TABLE state_name (
    StateID INT PRIMARY KEY IDENTITY(1,1),
    StateName NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- 2. student_master table
CREATE TABLE student_master (
    StudentID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL,
    Age INT NOT NULL,
    DOB DATE NOT NULL,
    Address NVARCHAR(255) NOT NULL,
    StateID INT NOT NULL,
    PhoneNumber NVARCHAR(20) NOT NULL, -- Regex validation required on frontend
    PhotoPath NVARCHAR(255), -- Path to the compressed photo file
    CONSTRAINT FK_Student_State FOREIGN KEY (StateID) REFERENCES state_name(StateID)
);
GO

-- 3. student_detail table (for subjects)
CREATE TABLE student_detail (
    DetailID INT PRIMARY KEY IDENTITY(1,1),
    StudentID INT NOT NULL,
    SubjectName NVARCHAR(100) NOT NULL,
    CONSTRAINT FK_Detail_Student FOREIGN KEY (StudentID) REFERENCES student_master(StudentID) ON DELETE CASCADE
);
GO

-- 4. users table (for admin login)
CREATE TABLE users (
    Username NVARCHAR(50) PRIMARY KEY,
    Password NVARCHAR(255) NOT NULL -- Storing as plain text for simplicity as per legacy requirement, but best practice is to hash
);
GO

-- Insert dummy user (admin/admin)
INSERT INTO users (Username, Password) VALUES ('admin', 'admin');
GO

-- Stored Procedures for SqlDataAdapter (Optional but highly recommended for this pattern)

-- Stored Procedure to get all students
CREATE PROCEDURE GetAllStudents
AS
BEGIN
    SELECT
        sm.StudentID,
        sm.Name,
        sm.Age,
        sm.Address,
        sn.StateName AS State,
        sm.PhoneNumber,
        sm.PhotoPath,
        (
            SELECT STRING_AGG(SubjectName, ', ')
            FROM student_detail sd
            WHERE sd.StudentID = sm.StudentID
        ) AS Subjects
    FROM
        student_master sm
    INNER JOIN
        state_name sn ON sm.StateID = sn.StateID;
END
GO

-- Stored Procedure to get a single student
CREATE PROCEDURE GetStudentById
    @StudentID INT
AS
BEGIN
    SELECT * FROM student_master WHERE StudentID = @StudentID;
    SELECT * FROM student_detail WHERE StudentID = @StudentID;
END
GO

-- Stored Procedure to get all states
CREATE PROCEDURE GetAllStates
AS
BEGIN
    SELECT StateID, StateName FROM state_name ORDER BY StateName;
END
GO

-- Stored Procedure to insert a new state
CREATE PROCEDURE InsertState
    @StateName NVARCHAR(100)
AS
BEGIN
    INSERT INTO state_name (StateName) VALUES (@StateName);
    SELECT SCOPE_IDENTITY() AS StateID;
END
GO

-- Stored Procedure to delete a student (ON DELETE CASCADE handles student_detail)
CREATE PROCEDURE DeleteStudent
    @StudentID INT
AS
BEGIN
    DELETE FROM student_master WHERE StudentID = @StudentID;
END
GO

-- Stored Procedure for user login
CREATE PROCEDURE UserLogin
    @Username NVARCHAR(50),
    @Password NVARCHAR(255)
AS
BEGIN
    SELECT Username FROM users WHERE Username = @Username AND Password = @Password;
END
GO
