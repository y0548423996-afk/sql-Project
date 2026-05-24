--פרוייקט דיתי שרגא✌️✌️✌️✌️✌️✌️✌️❤️❤️❤️❤️❤️❤️❤️
truncate table subscriptions_type
---------------------------------------------------------------------------------f1👍
----תקינות תעודת זהות----
create function fn_f1(@tz varchar(10) )
returns varchar(20)
as
begin 
declare @result varchar(20)
if(len(@tz)=9)
 set @result ='תעודת זהות תקינה'
else 
 set @result = 'תעודת זהות לא חוקית'
  return @result
end
select dbo.fn_f1('123486789')--שימוש
----------------------------------------------------------------------------------p1🤦‍
select *,dbo.fn_f1(tz) from [dbo].[workers]
--פונקציה שמשתמשת בפונקציה נוספת
-------הרשמת מתאמנת חשה-------
create procedure pr_p1 ( @tz varchar(9),
    @first_name varchar(15),
    @last_name varchar(15),
    @phone varchar(10),
    @city_id int,
    @subscription_id int,
	@program_id int)
as
begin
if exists (select 1 from trainees where tz =@tz)
begin 
select 'התלמידה קיימת במערכת!!!'
end
else if(dbo.fn_f1(@tz)='תעודת זהות לא חוקית')
begin
print 'תעודת זהות לא חוקית'
end
else ---מכניס את הנתונים לטבלה
begin
insert into trainees (tz, first_name, last_name, phone, city_id, subscription_id)
    values (@tz, @first_name, @last_name, @phone, @city_id, @subscription_id)
end
end
exec pr_p1 --שימוש
    @tz = '876543219',   
    @first_name = 'שרה',  
    @last_name = 'קרמר',    
    @phone = '0548490958',   
    @city_id = 2,         
    @subscription_id = 3,   
    @program_id = 1
----------------------------------------------------------------------------------p2✅
--נותנת מדליה למי שיש משכורת הכי גבוהה וגם עובד הכי הרבה שנים
create procedure pr_p2
as
begin
    declare @max_salary int;
    declare @oldest_worker_id bigint;
  -- שלב 1:המשכורת הכי גבוהה 
set @max_salary=(select  max(salary_per_hour) from workers)
 --שלב 2 הבנאדם שלו מגיע המדליה
set @oldest_worker_id=(select top 1 tz from workers 
where salary_per_hour= @max_salary
order by date_start_work)
    -- שלב 3: מוסיפים עמודה עם הערך "מדליה" לעובד שנמצא
update workers
    set remark = 'מדליה'
    where tz= @oldest_worker_id;
 print 'העובד עם המשכורת הכי גבוהה והוותק הכי גבוה קיבל מדליה'
end
exec pr_p2--קריאה לפורצדורה
----------------------------------------------------------------------------------p3🤩
alter procedure pr_p3
as
begin
    --  הצגת המתאמנים עם הכי הרבה פעמים שהתאמנו 
    select t.trainee_id from trainees t 
    join (
        select top 1 with ties t.trainee_id, count(*) as c from trainees t
        join program p on t.trainee_id = p.trainee_id
        group by t.trainee_id
        order by c desc) d on d.trainee_id = t.trainee_id; 
 print 'המתאמנים שמתאמנים הכי הרבה הוצגו בהצלחה';
end;
exec pr_p3;
----------------------------------------------------------------------------------p4🙆
alter procedure pr_p4
as
begin
    -- יצירת טבלה זמנית לשמירת המתאמנים עם הכי הרבה פעמים של אימון
    create table #toptrainees (trainee_id int);
	-- הכנסת הנתונים מפרוצדורה 3 לטבלה הזמנית
    insert into #toptrainees (trainee_id)
    exec pr_p3;
    update trainees 
    set status = 'מתאמן מנצח'
    where trainee_id in(select trainee_id from #toptrainees);
    print 'הסטטוס של המתאמנים עם הכי הרבה פעמים של אימון עודכן בהצלחה';
 drop table #toptrainees;
end;
exec pr_p4
-------------------------------------------------------------------------------------------f2🥱
alter function fn_f2(@tz varchar(9))
returns varchar(50)
as
begin 
    declare @result varchar(50); 
    declare @salary_per_hour int;
    declare @worker_type_id int;  
    declare @avg_salary int;
	set @worker_type_id = (select top 1 worker_type_id from workers w where w.tz = @tz);
    set @salary_per_hour=(select top 1 salary_per_hour from workers w where w.tz = @tz);
	set @avg_salary =(select avg(salary_per_hour) from workers where worker_type_id=@worker_type_id )
     if (@salary_per_hour > @avg_salary)
        set @result = 'השכר גבוה מהממוצע';
    else if( @salary_per_hour < @avg_salary)
        set @result = 'השכר נמוך מהממוצע';
    else
        set @result = 'השכר שווה לממוצע';
    return @result;
end;
select dbo.fn_f2('456789123')
-------------------------------------------------------------------------------------------p5😀
-----בפונקציה 2)פורצדורה נוספת שמשתמשת בפונקציה נוספת )
----מוסיפב שדה לעוד האם השכר שלו גבוה/ נמוך/ שווה לממוצע
alter procedure pr_p5
as
begin
        --עדכון כל עובד בעזרת הפונקציה 
    update workers   
	set salary_comparison=dbo.fn_f2(workers.tz);
print 'העמודה salary_comparison עודכנה בהצלחה עבור כל העובדים';
end
exec pr_p5

select * from workers
-------------------------------------------------------------------------------------------view🏖️
create view v_trainees_program as
select t.trainee_id, t.first_name, t.last_name, p.program_id, p.hour_open, p.hour_close
from trainees t
join program p on t.trainee_id = p.trainee_id;


select * from v_trainees_program;
-----------------------------------------------------------------------------------------f3❤️
--הפונקציה תחזיר את השם של המאמן שמדריך הכי הרבה אימונים למתאמן מסוים
create function fn_f3(@tz varchar(9))
returns varchar(30)
as
begin
declare @ret varchar(30);
with cte_f3 as
(
select top 1  p.worker_id, w.first_name,w.last_name, count(*)as countt from  program p
join workers w on w.worker_id=p.worker_id
where p.trainee_id=(select trainee_id from trainees where tz=@tz)
group by  p.worker_id, w.first_name,w.last_name 
order by countt desc
)
 select @ret = first_name + '  ' + last_name from cte_f3 
return @ret
end
select dbo.fn_f3(216234179)

-------------------------------------------------------------------------------------------------------trigger😮‍💨
create trigger trg_checksalary
on workers
for insert
as
begin
    begin tran;  -- מתחילים טרנזקציה
  -- אם יש עובד עם משכורת נמוכה מ-40, נבטל את הפעולה
   if exists (select 1 from inserted where salary_per_hour< 40)
    begin
        rollback;  
        print 'שגיאה! לא ניתן להכניס עובד עם משכורת נמוכה מ-40';
    end
    else
    begin
        commit; --אישור😉
    end
end;
--בדיקה שהטריגר עובד
insert into workers (tz, first_name, last_name, phone, city_id, date_start_work, salary_per_hour, worker_type_id)
values ('234567891', 'ליה', 'רוזנברג', '0541234567', 2, '2025-02-25', 35, 3);
-----------------------------------------------------------------------------------------------שליפות🤔
--שליפת כל העובדים (שנמצאים בטבלת תכנית) -שהם מאמנים.....
select worker_id from workers
intersect
select worker_id from program
-----------------------------------------------------------------------------------------------while
--------בדיקה אם יש עובד עם שכר נמוך מחמישים ריצה בלולאה עד שאני מוצאת
declare @id_w int 
set @id_w=1;
declare @salary int 
set @salary=(select salary_per_hour from workers 
where worker_id=@id_w)
set @id_w=@id_w+1
while(@salary>50)
begin
set @salary=(select salary_per_hour from workers where worker_id=@id_w)
set @id_w=@id_w+1
if not exists(select salary_per_hour from workers where worker_id=@id_w)
break;
end
if(@salary<50)
print  'נמצא שכר נמוך מחמישים:'+'   '+cast(@salary as varchar(10))
else
print 'לא נמצא שכר נמוך מחמישים'
-----------------------------------------------------------------------------------------------
------------------- למשל העלאה בשכר ב-10
update workers 
set salary_per_hour = salary_per_hour + 10 
from workers w
left join cities c on w.city_id = c.city_id
where c.city_name = 'ביתר';
------------------------------------------------------------------------------------------------
--שאילתה שמחפשת מתאמנת שעוד לא התאמנה אף פעם  
select t.trainee_id, t.first_name, t.last_name
from trainees t
left join program p on t.trainee_id = p.trainee_id  
where p.trainee_id is null 
------------------------------------------------------------------------------------------------
select *,row_number()over(partition by trainee_id order by program_id  asc) AS rn
from program
---------------------------------------------------------------------------------------------------
SELECT r.room_id, r.room_name
FROM rooms r
LEFT JOIN program p ON r.room_id = p.room_id  -- חיבור בלי סינון פנימי
WHERE p.program_id IS NULL  -- רק חדרים שאין להם תכנית
---------------------------------------------------------------------------------------------------
-- המתאמנים שלא שובצו לשום תכנית שנמצאת בחדרים שיכולים להכיל מתחת 10 מתאמנים.
SELECT t.trainee_id, t.first_name, t.last_name
FROM trainees t
LEFT JOIN program p ON t.trainee_id = p.trainee_id 
                   AND p.room_id IN (SELECT room_id FROM rooms WHERE max_trainees <10)
WHERE p.program_id IS NULL;

-------------------------------------------------------------------------------------------insert into select
--טבלה Veteran_worker נוצרה עבור עובדים ותיקים
--✅ הוכנסו עובדים שהתחילו לעבוד לפני 2024-01-01
create table Veteran_worker (
   Veteranworker_id int not null,
    first_name varchar(50),
    last_name varchar(50),
  date_start_work date not null,
   salary int not null,
   constraint pk_Veteran_worker primary key (Veteranworker_id)
   )
insert into veteran_worker (veteranworker_id, first_name, last_name, date_start_work, salary)
select worker_id, first_name, last_name, date_start_work, salary_per_hour 
from workers
where date_start_work < '2024-01-01';
select * from Veteran_worker
---------------------------------------------------------------------------------------דינאמי

select 
    'select ' + string_agg(c.name, ', ') + ' from ' + t.name 
from sys.tables t
join sys.columns c on t.object_id = c.object_id
group by t.name;


---------------------------------------------------------------------------------------------------cross apply
--כמו (JOIN)
select * from program p
cross apply(
	select * from workers w
	where w.worker_ID=p.worker_ID
) d
---------------------------------------------------------------------------------------------------outer apply???
--כמו (left JOIN)
select * from program p
outer apply(
	select * from workers w
	where w.worker_ID=p.worker_ID
) d
--------------------------------------------------------------------------------------------try ו-catch---לא עובד
--בדיקה כשמכניסים עובד לטבלת תכנית האם הוא קיים בכלל והוא באמת מאמן
declare @worker_id int=4, @trainee_id int=2, @room_id int=1,@hour_open time='08:00',
@hour_close time='10:00' ;
begin try
    -- בדיקה אם העובד קיים ויש לו סוג עובד שהוא מאמן 
    if exists(select * from workers where worker_id=@worker_id and worker_type_id=3)
	  begin
	 --  print 'בדיקה האם נכנס לכאן בכלל';
        -- הכנסת הנתונים לטבלת תוכנית
        insert into program (worker_id, room_id, hour_open, hour_close)
        values (@worker_id, @room_id, @hour_open, @hour_close);
        print 'הנתונים הוזנו בהצלחה לתכנית';
    end
    else
    begin
        print 'העובד לא קיים במערכת או שהוא לא מאמן';
    end
	end try
	begin catch
	select ERROR_MESSAGE()
    print 'שגיאה במהלך הפעולה';
 end catch


