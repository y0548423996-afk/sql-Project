-------פרוייקט דיתי שרגא
--בניית הדטבייס והכנסת נתונים
use master 
create database gym4 collate hebrew_100_ci_as
go
use gym4
go
--drop database gym4
-- יצירת טבלה עבור ערים
create table cities(
    city_id int identity(1,1),
    city_name varchar(15) not null
	constraint pk_ciyies primary key(city_id)
)

-- יצירת טבלה עבור סוגי מנוי
create table subscriptions_type (
  subscription_id int identity(1,1),
   subscription_type varchar(10) not null,
    price bigint not null,
	constraint pk_subscriptions_type primary key (subscription_id)
)

-- יצירת טבלה עבור סוגי תפקידים
create table worker_types (
   worker_type_id int identity(1,1),
   worker_type_name varchar(10) not null
	constraint pk_roles_types primary key (worker_type_id) 
)

-- יצירת טבלה עבור מתאמנים
create table trainees (
    trainee_id int identity(1,1),
	tz varchar(9) not null,--תז
    firs_tname varchar(15) not null,
	last_name varchar(15) not null,
     phone varchar(10) null,
	city_id int null,
	subscription_id int not null,---קוד מנוי
status varchar(20)  null,
 constraint pk_trainee_id primary key (trainee_id),
 constraint fk_trainees_cities foreign key (city_id) references cities(city_id),
  constraint fk_trainees_subscriptions_type foreign key (subscription_id) references subscriptions_type(subscription_id)
)
EXEC sp_rename 'trainees.firs_tname', 'first_name', 'COLUMN';
-- יצירת טבלה עבור עובדים
create table workers (
 worker_id int identity(1,1),
 tz varchar(9) not null,
 first_name varchar(15) not null,
 last_name varchar(15) not null,
 phone varchar(10) null,
city_id int null,
worker_type_id int null,
date_start_work date not null,
salary_per_hour int null,
salary_comparison nvarchar(20) null,
constraint pk_workers primary key (worker_id),
constraint fk_workerss_cities foreign key (city_id) references cities(city_id),
constraint fk_workers_worker_types foreign key (worker_type_id) references worker_types(worker_type_id)
)
alter table workers
add remark varchar(10) null


--טבלת סוגי חדרי אימון
create table rooms(
room_id int identity(1,1),
room_name varchar(20) not null,
max_trainees int  null,
constraint pk_rooms primary key (room_id)
)
 --טבלת סוגי תכנית
create table program(
program_id int identity(1,1),
worker_id int not null,
room_id int not null,
hour_open time not null,
hour_close time not null,
trainee_id int not null,
constraint pk_program primary key (program_id),
constraint fk_program_rooms foreign key (room_id) references rooms(room_id)
)
alter table program
add constraint fk_programs_trainees foreign key (trainee_id) references trainees(trainee_id)
alter table  program
add constraint fk_programs_workers foreign key (worker_id) references workers(worker_id)




insert into [dbo].[cities]([city_name])
values('ירושלים'),('בני ברק'),('בית שמש'),('ביתר'),('מודיעין'),('תל אביב')

insert into [dbo].[subscriptions_type]([subscription_type],[price])
values('חודשי',200),('חצי שנתי',800),('שנתי',1200)

insert into [dbo].[worker_types]([worker_type_name])
values('מזכירה'),('מנהלת'),('מאמנת'),('מנקה')
-----------
-- הכנסת נתונים לטבלת trainees
insert into [dbo].[trainees] ([tz], [first_name], [last_name], [phone], [city_id], [subscription_id])
values 
(216234179, 'דיתי', 'שרגא', '0548423996', 1, 2),
(123456789, 'שירה', 'כהן', '0548490925', 4, 3),
(987654321, 'אביגיל', 'לוי', '0548468333', 1, 3),
(102938475, 'יובל', 'בן דוד', '0521364987', 4, 2),
(564738291, 'רוני', 'מזרחי', '0532468975', 5, 1),
(193847562, 'מיה', 'גולדברג', '0503748590', 6, 3);

insert into [dbo].[rooms]([room_name],max_trainees)
values('ספינינג',10),('ארובי',23),('פילאטיס',7),('סטודיו',15),('קלאסי', 15)


-- הכנסת נתונים לטבלת workers
insert into [dbo].[workers] ([tz], [first_name], [last_name], [phone], [city_id], [date_start_work], [salary_per_hour],[worker_type_id] )
values 
(234567891, 'טלי', 'פילץ', '0548423995', 2, '2024-02-19', 60, 1),
(345678912, 'תמר', 'מן', '0548490924', 5, '2025-03-02', 70, 2),
(456789123, 'מלי', 'קב', '0548468332', 6, '2025-01-01', 50, 3),
(234567891, 'שושי', 'גנוט', '0548423991', 5, '2023-02-19', 40, 3),
(567890123, 'רותם', 'כהן', '0548521345', 1, '2025-02-01', 65, 1),
(678901234, 'נועה', 'לוי', '0548632457', 2, '2025-03-01', 80, 2),
(789012345, 'רוני', 'מזרחי', '0548743568', 3, '2024-12-15', 70, 3),
(890123456, 'אור', 'ברק', '0548854679', 4, '2025-01-20', 75, 4),
(901234567, 'מיה', 'גולדברג', '0548965780', 5, '2024-11-30', 85, 1);

delete from workers 
 where worker_id=9

insert into program (worker_id, room_id,hour_open, hour_close,trainee_id)
values
-- שיעורים חדשים עם מאמנים שונים
(1, 2,  '10:00', '12:00',1), 
(1, 3,  '12:00', '14:00',2), 
(4, 1,  '08:00', '10:00',1), 
(7, 4,  '14:00', '15:30',3), 
(4, 1, '16:00', '18:00',4), 
(4, 2,  '18:30', '19:30', 3), 
(1, 3,  '20:00', '22:00', 6), 
(7, 1,  '09:00', '11:00',  2), 
(1, 2, '11:30', '13:30',  3), 
(7, 3,  '14:00', '16:00',  1), 
(1, 4,  '17:00', '18:30',  3), 
(4, 1,  '19:00', '21:00', 2), -- שיעור ספינינג נוסף עם מאמן 3
(4, 2,  '07:00', '08:00',  1), -- אירובי בשעות הבוקר עם מאמן 4
(7, 3,  '20:00', '22:00',  1) -- פילאטיס מתקדם עם מאמן 5

truncate table program;
select getdate(), suser_name(),HOST_NAME()
UPDATE workers
SET tz= 123456689
WHERE phone = '0548423995';
