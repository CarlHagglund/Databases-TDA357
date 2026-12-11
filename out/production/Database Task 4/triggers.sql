CREATE FUNCTION compact()
RETURNS trigger AS $$
BEGIN
UPDATE WaitingList SET position = position-1
WHERE course = OLD.course AND position > OLD.position;
RETURN OLD;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER waiting_deleted
AFTER DELETE
ON WaitingList
FOR EACH ROW
EXECUTE PROCEDURE compact();



CREATE FUNCTION RegistrationsCheck()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
allreadyReg boolean;
classCapacity int;
regAmount int;
nextSlot int;
preReq boolean;
alreadyPassed boolean;

BEGIN 
    
    SELECT EXISTS(
     SELECT student, course FROM Registrations WHERE
     student = NEW.student AND course = NEW.course
    ) INTO allreadyReg;

    IF allreadyReg THEN RAISE EXCEPTION 'ALREADY REGISTERED';
    END IF;
    
    SELECT EXISTS(
        SELECT 1
        FROM PreRequesits
        WHERE PreRequesits.courseID = NEW.course 
        AND NOT EXISTS(
            SELECT 1 
            FROM PassedCourses
            WHERE PassedCourses.student = NEW.student
            AND PassedCourses.course = PreRequesits.courseReq
        )) INTO preReq;

        IF preReq THEN RAISE EXCEPTION 'MISSING PREREQUISITES';
        END IF;
   
    SELECT EXISTS(
        SELECT 1
        FROM PassedCourses
        WHERE course = NEW.course AND student = NEW.student
        ) INTO alreadyPassed;

    IF alreadyPassed THEN RAISE EXCEPTION 'ALREADY PASSED';
    END IF;

    
    SELECT COUNT(*)
    INTO regAmount FROM Registrations 
    WHERE Registrations.course = NEW.course AND  Registrations.status = 'registered';

    
    SELECT capacity
    INTO classCapacity
    FROM LimitedCourses
    WHERE code = NEW.course;
    --hämtar nästa position i Waitinlist
    SELECT COALESCE(MAX(position), 0) + 1
    INTO nextSlot
    FROM WaitingList
    WHERE course = NEW.course;


    IF (classCapacity IS NULL OR regAmount < classCapacity) THEN INSERT INTO Registered(student, course) VALUES(NEW.student, NEW.course);

    ELSIF regAmount >= classCapacity THEN INSERT INTO WaitingList(student, course, position) VALUES(NEW.student,NEW.course, nextSlot);

    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_registrations_check
INSTEAD OF INSERT ON Registrations
FOR EACH ROW
EXECUTE FUNCTION RegistrationsCheck();

-------------------------------------------------------------------------------------------------------------------------------------------



CREATE FUNCTION DeleteRegistration()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
regAmount int;
classCapacity int;
allreadyReg boolean;
firstSlot int := 1; 

BEGIN
    
    
    DELETE FROM Registered WHERE student = OLD.student AND course = OLD.course;
    DELETE FROM WaitingList WHERE student = OLD.student AND course = OLD.course;

    
    SELECT capacity
    INTO classCapacity
    FROM LimitedCourses
    WHERE code = OLD.course;

    SELECT COUNT(*)
    INTO regAmount
    FROM Registrations 
    WHERE Registrations.course = OLD.course AND  Registrations.status = 'registered';


    IF regAmount < classCapacity 
    THEN INSERT INTO Registered(student, course) 
    SELECT student, course
    FROM WaitingList 
    WHERE position = firstSlot AND course = OLD.course;

    DELETE FROM WaitingList
    WHERE position = firstSlot AND course = OLD.course;
    
    END IF;

    RETURN OLD;
END;

$$;

CREATE TRIGGER trg_delete_reg
INSTEAD OF DELETE ON Registrations
FOR EACH ROW
EXECUTE FUNCTION DeleteRegistration();