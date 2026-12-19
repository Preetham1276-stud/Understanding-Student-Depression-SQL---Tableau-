create database Tableau_Project 

use tableau_Project

select * from [Depression Student Dataset]

select Gender, count(*) [Count] from [Depression Student Dataset]
group by Gender

-- Updatig female to F and male to M

update [Depression Student Dataset]
set Gender = 'F' where Gender = 'Female'
update [Depression Student Dataset]
set Gender = 'M' where Gender = 'Male'

select Gender, count(*) [Count] from [Depression Student Dataset]
group by Gender

select * from [Depression Student Dataset] where gender is null

select * from [Depression Student Dataset] where gender = ' '

-- adding age group column -- 

select age, count(*) [Count] from [Depression Student Dataset]
group by Age
order by age desc

alter table [Depression Student Dataset] 
add Age_Group varchar(max)

update [Depression Student Dataset]
set Age_Group = 
case when age between 18 and 24 then 'A1'
else case when age between 24 and 30 then 'A2'
else 'A3' end end

select * from [Depression Student Dataset]

select age_group, count(*) [Count] from [Depression Student Dataset]
group by Age_group

-- Column distributn on remaining columns -- 

select * from INFORMATION_SCHEMA.columns 
where table_name like 'Depression Student Dataset'

select Academic_Pressure, count(*) from [Depression Student Dataset]
group by Academic_Pressure

select Study_Satisfaction, count(*) from [Depression Student Dataset]
group by Study_Satisfaction

select Sleep_Duration, count(*) from [Depression Student Dataset]
group by Sleep_Duration

select Dietary_Habits, count(*) from [Depression Student Dataset]
group by Dietary_Habits

select Have_you_ever_had_suicidal_thoughts, count(*) from [Depression Student Dataset]
group by Have_you_ever_had_suicidal_thoughts

select Study_Hours, count(*) from [Depression Student Dataset]
group by Study_Hours

select Financial_Stress, count(*) from [Depression Student Dataset]
group by Financial_Stress

select Family_History_of_Mental_Illness, count(*) from [Depression Student Dataset]
group by Family_History_of_Mental_Illness

select Depression, count(*) from [Depression Student Dataset]
group by Depression

-- Adding index column and updating depression column 

select * from [Depression Student Dataset]

alter table [Depression Student Dataset]
add Index_Column int identity(1,1)

select * from INFORMATION_SCHEMA.columns 
where table_name like 'Depression Student Dataset'

-- Updating datatypes -- 

alter table [Depression Student Dataset]
alter column Depression VARCHAR(MAX)

update [Depression Student Dataset]
set Depression = 'No' where Depression = '0'

update [Depression Student Dataset]
set Depression = 'Yes' where Depression = '1'

select * from [Depression Student Dataset]

select Depression, count(*) from [Depression Student Dataset]
group by Depression

select * from [Depression Student Dataset]







