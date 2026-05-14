CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

-- Dữ liệu mẫu bảng Course
INSERT INTO Course VALUES
('C00001','Database Systems',3),
('C00002','Programming C',4),
('C00003','Web Development',3),
('C00004','Marketing Basics',2),
('C00005','Financial Accounting',3),
('C00006','Data Structures',4);

-- Dữ liệu mẫu bảng Enrollment
INSERT INTO Enrollment VALUES
('S00001','C00001',8.5),
('S00001','C00002',7.8),
('S00001','C00006',9.0),

('S00002','C00001',6.5),
('S00002','C00003',7.0),

('S00003','C00004',8.8),
('S00003','C00005',7.9),

('S00004','C00005',9.2),

('S00005','C00002',8.0),
('S00005','C00003',8.4),

('S00006','C00004',6.9),

('S00007','C00005',7.5),

('S00008','C00001',8.1),
('S00008','C00006',8.7);

create view ViewStudentBasic as
select s.StudentID, s.FullName, d.DeptName
from Student s
inner join Department d on s.DeptID = d.DeptID;

select * from ViewStudentBasic;

create index idxFullName 
on Student (FullName);

DELIMITER //

create procedure GetStudentsIT ()
	begin
		select s.StudentID, s.FullName, d.DeptName
		from Student s
		inner join Department d on s.DeptID = d.DeptID
        where d.DeptName = 'Information Technology';
	end //
    
DELIMITER ;

call GetStudentsIT;

create view ViewStudentCountByDept as
select DeptName, count(StudentID) as so_luong_sv
from Department d
inner join Student s on s.DeptID = d.DeptID
group by DeptName;

select d.DeptName,
(select max(so_luong_sv) from ViewStudentCountByDept) as SV
from Department d 
inner join Student s on s.DeptID = d.DeptID
group by d.DeptName
having count(s.StudentID) = (select max(so_luong_sv) from ViewStudentCountByDept);

DELIMITER //
create procedure GetTopScoreStudent (in varCourseID VARCHAR(6))
	begin 
		select s.StudentID, s.FullName, c.CourseName, e.Score
        from Student s
        inner join Enrollment e on e.StudentID = s.StudentID
		inner join Course c on e.CourseID = c.CourseID
        where e.CourseID = varCourseID
		and e.Score = (select max(Score) from Enrollment where CourseID = varCourseID) ;
	end //
DELIMITER ;

call GetTopScoreStudent ('C00001');