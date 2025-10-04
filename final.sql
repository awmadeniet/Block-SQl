create database Customers_transactions;
SET SQL_SAFE_UPDATES = 0;
update customers set Gender = NULL where Gender = "";
update customers set Age = NULL where Age = "";

alter table customers modify Age INT NULL;

select * from customers;

create table transactions
(date_new date,
Id_check INT,
ID_client INT,
Count_products decimal(10,3),
Sum_payment decimal(10,2)
);


load data infile 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\transactions_info.xlsx - TRANSACTIONS.csv'
into table transactions
fields terminated by ','
lines terminated by '\n'
ignore 1 rows;

show variables like 'secure_file_priv';

select * from transactions;

SET GLOBAL net_read_timeout=600;
SET GLOBAL net_write_timeout=600;
SET GLOBAL wait_timeout=600;
SET GLOBAL interactive_timeout=600;


-- task 1

select t.ID_client, sum(t.Sum_payment) / count(t.Id_check) as avg_check, sum(t.Sum_payment) / 12 as avg_month, count(t.Id_check) as sum_check
from transactions t
where t.date_new between '2015-06-01' and '2016-06-01'
group by t.ID_client
having (
select count(distinct month(tr.date_new)) 
from transactions tr 
where tr.ID_client = t.ID_client and
date_new between '2015-06-01' and '2016-06-01' group by ID_client) = 12; 

-- Error Code: 2013. Lost connection to MySQL server during query (((


with count_month as (
	select ID_client
	from transactions
    where date_new between '2015-06-01' and '2016-06-01' 
    group by ID_client
    having count(distinct month(date_new)) = 12
)

select t.ID_client, sum(t.Sum_payment) / count(t.Id_check) as avg_check, sum(t.Sum_payment) / 12 as avg_month, count(t.Id_check) as sum_check
from transactions t join count_month c on t.ID_client = c.ID_client
where t.date_new between '2015-06-01' and '2016-06-01'
group by t.ID_client; 


-- 2 task (A)

select DATE_FORMAT(date_new, '%Y-%m') as month, avg(Sum_payment) as avg_check_sum from transactions
group by date_new
order by month;

-- 2 task (B)

select DATE_FORMAT(date_new, '%Y-%m') as month, count(Id_check) as avg_check_count from transactions
group by date_new
order by month;

-- 2 task (C)

select DATE_FORMAT(date_new, '%Y-%m') as month, count(distinct ID_client) as avg_client_count from transactions
group by date_new
order by month;

-- 2 task (D)

select DATE_FORMAT(date_new, '%Y-%m') as month, count(Id_check) as check_month, 
(count(Id_check) / (select count(Id_check) from transactions))*100.0 as transaction_share_check
from transactions
group by date_new
order by month;

select DATE_FORMAT(date_new, '%Y-%m') as month, sum(Sum_payment) as pay_month, 
(sum(Sum_payment) / (select sum(Sum_payment) from transactions))*100.0 as transaction_share_payment
from transactions
group by date_new
order by month;

-- 2 task (E)

select DATE_FORMAT(t.date_new, '%Y-%m') as month, c.Gender, 
count(t.Id_check) as check_gender,
(count(t.Id_check) / (select count(Id_check) from transactions))*100.0 as transaction_share_check,
sum(t.Sum_payment) as pay_gender, 
(sum(t.Sum_payment) / (select sum(Sum_payment) from transactions))*100.0 as transaction_share_payment
from transactions t join customers c on c.Id_client = t.ID_client
group by t.date_new, c.Gender
order by month, c.Gender desc;

-- 3 task

select if(c.age is not null, concat(floor(c.age/10)*10, '-', (floor(c.age/10)*10)+9), 'Missing ages') as group_age, 
count(t.Id_check) as check_count,
sum(t.Sum_payment) as pay_sum 
from transactions t join customers c on c.Id_client = t.ID_client
group by group_age
order by group_age;



select quarter(t.date_new) as quarter,
if(c.age is not null, concat(floor(c.age/10)*10, '-', (floor(c.age/10)*10)+9), 'Missing ages') as group_age, 
count(t.Id_check) as check_age,
(count(t.Id_check) / (select count(Id_check) from transactions))*100.0 as transaction_share_check,
sum(t.Sum_payment) as pay_age, 
(sum(t.Sum_payment) / (select sum(Sum_payment) from transactions))*100.0 as transaction_share_payment
from transactions t join customers c on c.Id_client = t.ID_client
group by quarter, group_age
order by quarter, group_age;


 