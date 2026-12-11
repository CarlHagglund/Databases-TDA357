CREATE TABLE Departments(
    departmentName TEXT NOT NULL,
    abbreviation TEXT NOT NULL,
    PRIMARY KEY (departmentName),
    UNIQUE (abbreviation)
);

CREATE TABLE Studyprograms(
    programName TEXT NOT NULL,
    programAbbreviation TEXT NOT NULL,
    PRIMARY KEY (programName)
);

CREATE TABLE Branches(
    name TEXT NOT NULL,
    program TEXT NOT NULL,
    PRIMARY KEY (name, program),
    FOREIGN KEY (program) REFERENCES Studyprograms(programName)
);

CREATE TABLE Students(
    idnr CHAR(10),
    name TEXT NOT NULL,
    login TEXT NOT NULL,
    program TEXT NOT NULL,
    PRIMARY KEY (idnr),
    FOREIGN KEY (program) REFERENCES Studyprograms(programName),
    UNIQUE (login),
    UNIQUE (idnr, program)
);

CREATE TABLE Courses (
    code TEXT NOT NULL CHECK(LENGTH(code) = 6),
    name TEXT NOT NULL,
    credits FLOAT NOT NULL CHECK(credits >= 0),
    department TEXT NOT NULL,
    PRIMARY KEY (code),
    FOREIGN KEY (department) REFERENCES Departments(departmentName)
);

CREATE TABLE LimitedCourses(
    code TEXT,
    capacity INT NOT NULL CHECK(capacity > 0),
    PRIMARY KEY (code),
    FOREIGN KEY (code) REFERENCES Courses(code)
);

CREATE TABLE Classifications(
    name TEXT,
    PRIMARY KEY (name)
);

CREATE TABLE Classified(
    course TEXT,
    classification TEXT,
    FOREIGN KEY (classification) REFERENCES Classifications(name),
    FOREIGN KEY (course) REFERENCES Courses(code),
    PRIMARY KEY (classification, course)
);

CREATE TABLE StudentBranches(
    student TEXT NOT NULL,
    branch TEXT NOT NULL,
    program TEXT NOT NULL,
    PRIMARY KEY (student),
    FOREIGN KEY (student, program) REFERENCES Students(idnr, program),
    FOREIGN KEY (branch, program) REFERENCES Branches(name, program)
);

CREATE TABLE MandatoryProgram(
    course TEXT NOT NULL,
    program TEXT NOT NULL,
    PRIMARY KEY (course, program),
    FOREIGN KEY (course) REFERENCES Courses(code),
    FOREIGN KEY (program) REFERENCES Studyprograms(programName)
);

CREATE TABLE MandatoryBranch(
    course TEXT NOT NULL,
    branch TEXT NOT NULL,
    program TEXT NOT NULL,
    PRIMARY KEY (course, branch, program),
    FOREIGN KEY (course) REFERENCES Courses(code),
    FOREIGN KEY (branch, program) REFERENCES Branches(name, program)
);

CREATE TABLE RecommendedBranch(
    course TEXT NOT NULL,
    branch TEXT NOT NULL,
    program TEXT NOT NULL,
    PRIMARY KEY (course, branch, program),
    FOREIGN KEY (course) REFERENCES Courses(code),
    FOREIGN KEY (branch, program) REFERENCES Branches(name, program)
);

CREATE TABLE Taken(
    student TEXT NOT NULL,
    course TEXT NOT NULL,
    grade TEXT NOT NULL CHECK (grade in ('3', '4', '5', 'U')),
    PRIMARY KEY (student, course),
    FOREIGN KEY (student) REFERENCES Students(idnr),
    FOREIGN KEY (course) REFERENCES Courses(code)
);

CREATE TABLE Registered(
    student TEXT NOT NULL,
    course TEXT NOT NULL,
    PRIMARY KEY (student, course),
    FOREIGN KEY (student) REFERENCES Students(idnr),
    FOREIGN KEY (course) REFERENCES Courses(code)
);

CREATE TABLE WaitingList(
    student TEXT NOT NULL,
    course TEXT NOT NULL,
    position INT NOT NULL CHECK (position > 0),
    PRIMARY KEY (student, course),
    FOREIGN KEY (student) REFERENCES Students(idnr),
    FOREIGN KEY (course) REFERENCES LimitedCourses(code),
    UNIQUE (course, position)
);

CREATE TABLE Hosts(
    department TEXT NOT NULL,
    program TEXT NOT NULL,
    PRIMARY KEY (department, program),
    FOREIGN KEY (department) REFERENCES Departments(departmentName),
    FOREIGN KEY (program) REFERENCES Studyprograms(programName)
);

CREATE TABLE PreRequesits(
    courseID TEXT NOT NULL,
    courseReq TEXT NOT NULL,
    PRIMARY KEY (courseID, courseReq),
    FOREIGN KEY (courseID) REFERENCES Courses(code),
    FOREIGN KEY (courseReq) REFERENCES Courses(code)
);