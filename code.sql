create database patient_tracker;

use patient_tracker;

-- 1)Departments
create table Departments(
dept_id integer primary key,
name varchar(100) Not null,
location varchar(100)
);

-- 2)Doctors

create table doctors(
doc_id integer primary key,
first_name varchar(50) not null,
last_name varchar(50) not null,
dept_id integer,
phone varchar(20),
email varchar(100),
foreign key (dept_id) references Departments(dept_id)
);

-- 3) Patients

create table Patients(
patient_id int auto_increment primary key,
first_name varchar(50) not null,
last_name varchar(50) not null,
dob date,
gender char(1),
phone varchar(20),
email varchar(100),
created_at timestamp default current_timestamp
);

-- 4)Visits

create table Visits(
visit_id int auto_increment primary key,
patient_id integer not null,
doc_id integer not null,
visit_date date not null,
reason varchar(255),
diagnosis varchar(255),
prescription varchar(255),
charge decimal(10,2) default 0.00,
created_at timestamp default current_timestamp,
foreign key (patient_id) references Patients(patient_id),
foreign key (doc_id) references doctors(doc_id)
);

-- Departments(inserting data)

insert into Departments(dept_id, name, location) values
(1, 'General Medicine', 'Building A'),
(2, 'Pediatrics', 'Building B'),
(3, 'Cardiology', 'Building C');


-- Doctors

insert into doctors(doc_id, first_name, last_name, dept_id, phone, email) values
(1, 'Asha', 'Rao', 1, '9876543210', 'asha_rao@gmail.com'),
(2, 'Rohit', 'Kumar', 3, '9876543222', 'rohit_K321@gmail.com'),
(3, 'Meera', 'Shah', 2 , '9876543333', 'meerashah98@gmail.com');

select * from doctors;

-- Patients
insert into Patients(patient_id, first_name, last_name, dob, gender, phone, email) values
(1, 'Karan', 'Singh', '1985-04-12', 'M', '9675846452', 'Karansingh85@gmail.com'),
(2, 'Anita', 'Das', '1995-09-30', 'F', '9002435361', 'Anida231@gmail.com'),
(3, 'Rita', 'Patel', '2010-07-15', 'F', '9323441232', 'RitaP765@gmail.com');

-- Visits
insert into Visits(visit_id, patient_id, doc_id, visit_date, reason, diagnosis, prescription, charge) values
(1, 1, 1, '2025-10-20', 'Fever & cough', 'Viral fever', 'Paracetamol 500mg', 500.00),
(2, 2, 3, '2025-10-21', 'Routine checkup', 'Healthy', NULL, 300.00),
(3, 1, 2, '2025-10-25', 'Chest pain', 'Angina', 'Nitroglycerin', 1500.00),
(4, 3, 2, '2025-10-26', 'Fever in child', 'Viral infection', 'Syrup', 700.00);

select * from Patients;

select * from Visits;
 
SELECT
    v.visit_id,
    v.visit_date,
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    dep.name AS department,
    v.reason,
    v.diagnosis,
    v.charge
FROM Visits v
JOIN Patients p ON v.patient_id = p.patient_id
JOIN Doctors d ON v.doc_id = d.doc_id
LEFT JOIN Departments dep ON d.dept_id = dep.dept_id
ORDER BY v.visit_date;



select * from visits where patient_id=1 order by visit_date;

select * from Visits where visit_date between '2025-10-20' and '2025-10-25';

select 
p.patient_id,
CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
count(v.visit_id) as visit_count,
sum(v.charge) as total_charges
from Patients p
Left join visits v on p.patient_id=v.patient_id
group by p.patient_id, p.first_name, p.last_name
order by total_charges desc;


select dep.name as department, count(*) as visits
from visits v
join doctors d on v.doc_id=d.doc_id
join departments dep on d.dept_id=dep.dept_id
group by dep.name;

select v.visit_id, v.visit_date, concat(p.first_name,' ',p.last_name) as patient_name, v.charge
from visits v
join patients p on v.patient_id=p.patient_id
order by v.charge desc
limit 2;

update visits 
set diagnosis = 'Acute Viral Fever'
where visit_id=1;

update visits 
set charge=charge*0.9
where visit_id=3;

delete from visits where visit_id=2;

delete from visits where patient_id=99;
delete from patients where patient_id=99;


start Transaction;

insert into patients(patient_id, first_name, last_name, dob, gender, phone, email)
values (4, 'Vikram','Nair','1978-02-01','M','9343287928','vikram_nair@gmail.com');

insert into visits(visit_id, patient_id, doc_id, visit_date, reason, diagnosis, charge)
values(5,4,1,'2025-10-29','Back Pain','Muscle strain', 800.00);

commit;

select * from patients;
select * from visits;

create index idx_visits_visit_date
on visits(visit_date);

create index idx_visits_patient 
on visits(patient_id);

show indexes from visits;

create view vw_visit_summary as
select 
v.visit_id,
v.visit_date,
p.patient_id,
concat(p.first_name, p.last_name) as patient_name,
concat(d.first_name, d.last_name) as doctor_name,
dep.name as department,
v.diagnosis,
v.charge
from visits v
join patients p on v.patient_id=p.patient_id
join doctors d on v.doc_id=d.doc_id
left join departments dep on d.dept_id=dep.dept_id;

select * from vw_visit_summary where visit_date >= '2025-10-25';

-- create audit table
create table visitaudit(
audit_id integer primary key,
visit_id integer,
changed_at timestamp default current_timestamp,
action varchar(20),
note varchar(255)
);

-- trigger

delimiter $$

create trigger trg_visit_insert
after insert on visits 
for each row
begin
insert into visitaudit(visit_id, patient_id, action, note)
values (new.visit_id, new.patient_id, 'insert',
concat('New visit added for patient Id',new._id));
end $$

-- recent visits
select * 
from vw_visit_summary
where visit_date>=date_sub(curdate(), interval 7 day);

SELECT p.patient_id, concat(p.first_name, p.last_name)AS patient_name\, COUNT(v.visit_id) AS visits
FROM Patients p
JOIN Visits v ON p.patient_id = v.patient_id
GROUP BY p.patient_id, p.first_name, p.last_name
HAVING COUNT(v.visit_id) > 1;

SELECT dep.name AS department, SUM(v.charge) AS revenue
FROM Visits v
JOIN Doctors d ON v.doctor_id = d.doctor_id
JOIN Departments dep ON d.dept_id = dep.dept_id
GROUP BY dep.name
ORDER BY revenue DESC;


