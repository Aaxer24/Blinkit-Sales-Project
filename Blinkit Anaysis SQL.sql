use blinkitdb;
select * from blinkit_data;
select count(*) from blinkit_data;

alter table blinkit_data
rename column `Item Fat Content` to Item_Fat_Content,
rename column `Item Identifier` to Item_Identifier,
rename column `Item Type` to Item_Type,
rename column `Outlet Location Type` to  Outlet_Location_Type,
rename column `Outlet Establishment Year` to Outlet_Establishment_Year;

SET SQL_SAFE_UPDATES = 0;
update blinkit_data
set Item_Fat_Content = 
case
when Item_Fat_Content in ('LF','low fat') then 'Low Fat'
when Item_Fat_Content in ('reg') then 'Regular'
else Item_Fat_Content
end;

select distinct(Item_Fat_Content) from blinkit_data;

-- KPI's REQUIREMENTS
# Total Sales
select cast(sum(Sales)/1000000 as decimal(10,2)) as Total_Sales_Millions 
from blinkit_data;

# Average Sales
select cast(avg(Sales) as decimal(10,0)) as Avg_Sales from blinkit_data;

# No of items
select count(*) as No_of_items from blinkit_data;

# Total sales for low fat content
select cast(sum(Sales)/1000000 as decimal(10,2)) as Total_Sales
from blinkit_data where Item_Fat_Content = 'Low Fat';

# Avg rating
select cast(avg(Rating) as decimal(10,2)) as Avg_Rating from blinkit_data;

-- GRANULAR REQUIREMENTS

-- 1. Total Sales, Avg Sales and Avg Rating by Fat Content

select Item_Fat_Content,
cast(sum(Sales) as decimal(10,2)) as Total_Sales, 
cast(avg(Sales) as decimal(10,0)) as Avg_Sales,
cast(avg(Rating) as decimal(10,2)) as Avg_Rating
from blinkit_data
group by Item_Fat_Content
order by Total_Sales Desc;
-- for year 2022
select Item_Fat_Content,
cast(sum(Sales)/1000 as decimal(10,2)) as Total_Sales_Thousands, 
cast(avg(Sales) as decimal(10,0)) as Avg_Sales,
cast(avg(Rating) as decimal(10,2)) as Avg_Rating
from blinkit_data
where Outlet_Establishment_Year = 2022
group by Item_Fat_Content
order by Total_Sales_Thousands Desc;


-- 2. Total Sales by Item Type

select Item_Type,
cast(sum(Sales) as decimal(10,2)) as Total_Sales, 
cast(avg(Sales) as decimal(10,0)) as Avg_Sales,
cast(avg(Rating) as decimal(10,2)) as Avg_Rating
from blinkit_data
group by Item_Type
order by Total_Sales Desc
limit 5;


-- 3. Fat Content by Outlet for Total Sales

select
Outlet_Location_Type,
IFNULL(sum(case when Item_Fat_Content = 'Low Fat' then sales else 0 end), 0) as Low_Fat,
IFNULL(sum(case when Item_Fat_Content = 'Regular' then sales else 0 end), 0) as Regular
from blinkit_data
group by Outlet_Location_Type
order by Outlet_Location_Type;


-- 4. Total Sales according to Establishment year

select Outlet_Establishment_Year,
cast(sum(sales) as decimal(10,2)) as Total_Sales
from blinkit_data
group by Outlet_Establishment_Year
order by Outlet_Establishment_Year asc;


-- 5. Percetage of Sales by Outlet Size

select Outlet_Size,
cast(sum(Sales) as decimal(10,2)) as Total_Sales,
cast(sum(Sales) * 100.0 / sum(sum(Sales)) over() as decimal(10,2)) as Sales_Percentage
from blinkit_data
group by Outlet_Size
order by Outlet_Size desc;


-- 6. Sales bu Outlet location

select Outlet_Location_Type,
cast(sum(Sales) as decimal(10,2)) as Total_Sales
from blinkit_data
group by Outlet_Location_Type
order by Outlet_Location_Type desc;


-- 7. All metrics by outlet type

select `Outlet Type`,
cast(sum(Sales) as decimal(10,2)) as Total_Sales, 
cast(avg(Sales) as decimal(10,0)) as Avg_Sales,
cast(avg(Rating) as decimal(10,2)) as Avg_Rating
from blinkit_data
group by `Outlet Type`
order by Total_Sales Desc;