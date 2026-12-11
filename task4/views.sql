-- This will likely be an exact copy of views.sql from task 1 (unless you have changed names in the database)

CREATE VIEW BasicInformation AS 
SELECT Students.idnr, Students.name, Students.login, Students.program ,StudentBranches.branch
FROM Students LEFT JOIN StudentBranches ON (idnr = student);

CREATE VIEW FinishedCourses AS
SELECT Taken.student, Taken.course, Courses.name AS courseName, Taken.grade, Courses.credits
FROM Taken JOIN Courses ON Taken.course = Courses.code;

CREATE VIEW Registrations AS
SELECT student, course, 'registered' AS status 
FROM Registered
UNION
SELECT student, course, 'waiting' AS status
FROM WaitingList;

CREATE VIEW PassedCourses AS
SELECT Taken.student, Taken.course, Courses.credits 
FROM Taken
JOIN Courses ON Taken.course = Courses.code 
WHERE Taken.grade != 'U';

CREATE VIEW RecommendedCourses AS  
    SELECT StudentBranches.student, RecommendedBranch.course, PassedCourses.credits
    FROM StudentBranches
    JOIN RecommendedBranch ON (StudentBranches.branch = RecommendedBranch.branch AND StudentBranches.program = RecommendedBranch.program)
    JOIN PassedCourses ON (StudentBranches.student = PassedCourses.student AND RecommendedBranch.course = PassedCourses.course);

CREATE VIEW UnreadMandatory AS
(SELECT Students.idnr AS student, MandatoryProgram.course
FROM Students JOIN MandatoryProgram ON (Students.program = MandatoryProgram.program)
UNION
SELECT StudentBranches.student, MandatoryBranch.course 
FROM StudentBranches JOIN MandatoryBranch ON (StudentBranches.branch = MandatoryBranch.branch AND StudentBranches.program = MandatoryBranch.program))
EXCEPT
SELECT student, course 
FROM PassedCourses;

CREATE VIEW StudentProgress AS 
SELECT student.idnr AS student,
    (SELECT COALESCE(SUM(PassedCourses.credits),0)
    FROM PassedCourses
    WHERE student.idnr = PassedCourses.student) AS totalCredits,

    (SELECT COUNT(*)
    FROM UnreadMandatory
    WHERE UnreadMandatory.student =student.idnr) AS mandatoryLeft,
    
    (SELECT COALESCE(SUM(PassedCourses.credits), 0)
    FROM PassedCourses
    JOIN Classified ON PassedCourses.course = Classified.course
    WHERE Classified.classification = 'math' 
    AND PassedCourses.student = student.idnr
    ) AS mathCredits, 

    (SELECT COUNT(*)
    FROM PassedCourses
    JOIN Classified ON PassedCourses.course = Classified.course
    WHERE Classified.classification = 'seminar' 
    AND PassedCourses.student = student.idnr) AS seminarCourses,

    (SELECT COALESCE(SUM(RecommendedCourses.credits), 0)
     FROM RecommendedCourses
     WHERE RecommendedCourses.student = student.idnr) AS RecommendedCourses

    FROM Students AS student;

CREATE VIEW PathToGraduation AS

SELECT

    student,
    totalCredits,
    mandatoryLeft,
    mathCredits,
    seminarCourses,(
    mandatoryLeft = 0
        AND mathCredits >= 20
        AND seminarCourses >= 1
        AND RecommendedCourses >= 10
    ) AS qualified
FROM StudentProgress;