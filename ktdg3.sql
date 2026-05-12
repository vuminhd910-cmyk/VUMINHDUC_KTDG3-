create database student_management; 
use student_management; 

create table students ( 
 student_id varchar(5) primary key , 
 full_name varchar(50) not null , 
 total_debt decimal(10,2) default 0 
 ); 
 
 create table subjects ( 
 subject_id varchar(5) primary key , 
 subject_name varchar(50) not null , 
 credits int check(credits > 0) 
 ); 
 
 create table grades ( 
 student_Id varchar(5), 
 subject_id varchar(5), 
 score decimal(4,2) check(score between 0 and 10) , 
 foreign key (student_id) references students(student_id), 
 foreign key (subject_id) references subjects(subject_id) 
 );  
 
 create table grade_log( 
 log_id int primary key auto_increment , 
 student_id varchar(5) , 
 old_score decimal(4,2) , 
 new_score decimal(4,2) , 
 change_date datetime default current_timestamp 
 ); 

INSERT INTO students (student_id, full_name, total_debt)
 VALUES 
('SV01', 'Nguyen Van An', 3500000.00),
('SV02', 'Ha Bich Ngoc', 5000000.00),
('SV03', 'Tran Minh Hoang', 0.00),
('SV04', 'Le Thu Thao', 1200000.00),
('SV05', 'Pham Quoc Bao', 0.00);

INSERT INTO subjects (subject_id, subject_name, credits)
 VALUES 
('CS01', 'Lap trinh C', 3),
('CS02', 'Co so du lieu', 4),
('CS03', 'Cau truc du lieu', 3),
('CS04', 'Lap trinh Web', 3),
('CS05', 'Mang may tinh', 3);

INSERT INTO grades (student_id, subject_id, score) 
VALUES 
('SV01', 'CS01', 8.5),
('SV01', 'CS02', 7.0),
('SV03', 'CS01', 9.0),
('SV03', 'CS03', 6.5),
('SV04', 'CS02', 8.0);

INSERT INTO grade_log (student_id, old_score, new_score, change_date) VALUES 
('SV01', 5.0, 8.5, '2026-05-10 08:30:00'); 

 -- câu 1 
DELIMITER //

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END //
DELIMITER ;  

-- câu 2 
start transaction ; 
insert into students ( student_id, full_name, total_debt) 
values ( 'SV02', 'Ha Bich Ngoc', 0) ;  

update students 
set total_debt = 5000000 
where student_id = 'SV02' ; 
commit ; 

-- câu 3 
DELIMITER // 
create trigger tg_log_grade_update 
after update on grades 
for each row 
begin 
if old.score <> new.score then 
   insert into grade_Log(student_id, old_score, new_score, change_date) 
   values(old.student_id, old.score, new.score, now()); 
end if ; 
end // 
DELIMITER ; 

-- câu 4 
DELIMITER // 
create procedure sp_pay_tuition() 
begin 
declare current_debt decimal(10,2) ; 
START TRANSACTION;

    UPDATE students 
    SET total_debt = total_debt - 2000000 
    WHERE student_id = 'SV01';

    SELECT total_debt INTO current_debt 
    FROM students 
    WHERE student_id = 'SV01';

    IF current_debt < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF; 

end // 







