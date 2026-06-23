Select * From menu_items;
Select * From order_details;

-- Objective 
-- Analyze data to:
-- produce the top perfoming menu
-- what menu item the top performing clients like

-- How Many distinct orders where made?
Select count(order_id) from
(Select distinct order_id 
from order_details) distict_orders;

-- What is the date range for the dataset?
Select min(order_date) As start_date, 
max(order_date) As end_date
From order_details;

-- Identifying null values in the dataset
Select * From order_details
Where item_id is null;

-- Identifying duplicates
Select * from 
(Select order_details_id, order_id, order_date,order_time, item_id, 
rank() over(partition by order_date, order_details_id, order_id, order_time 
order by order_details_id) As row_num 
from order_details)ranked_table;
-- Rank function together with the partition by treats every row as it's own individual group.

-- Data Modelling using Join functions.
Select order_details_id, order_id, order_date, order_time,menu_item_id, item_name, category, price 
From order_details As order_dets
Left Join menu_items As menu
On order_dets.item_id = menu.menu_item_id;

 -- Identifying duplicates and removing null values
With orders As (
Select order_details_id, order_id, order_date, order_time, menu_item_id, item_name, category, price 
From order_details As order_dets
Left Join menu_items As menu
On order_dets.item_id = menu.menu_item_id)
Select order_details_id, order_id, order_date, order_time, menu_item_id, item_name, category, price,
Rank() Over( Partition By order_details_id, order_id, order_date, order_time, menu_item_id, item_name, category, price) 
As ranked_rows
From orders
Where item_name Is Not Null;

-- Creating new table with clean data
Drop Table If Exists clean_orders;
Create Table clean_orders (order_details_id int,
order_id int,
order_date date,
order_time time,
menu_id int,
item_name Varchar (50),
category Varchar (50),
price float, 
ranked_rows int);
Insert Into clean_orders
With orders As (
Select order_details_id, order_id, order_date, order_time, menu_item_id, item_name, category, price 
From order_details As order_dets
Left Join menu_items As menu
On order_dets.item_id = menu.menu_item_id)
Select order_details_id, order_id, order_date, order_time, menu_item_id, item_name, category, price,
Rank() Over( Partition By order_details_id, order_id, order_date, order_time, menu_item_id, item_name, category, price) 
As ranked_rows
From orders
Where item_name Is Not Null;

Select * From clean_orders;

 -- Total menu items bought
 Select count(*) no_items
 From clean_orders;
 
-- Most Popular Menu (number of time menus were ordered)
Select item_name, count(order_id) no_orders
 from clean_orders
 Group By item_name
 Order By no_orders Desc;
 
 -- Unique orders
 Select Count(distinct order_id) unique_orders
 from clean_orders;
 
 -- Most popular menu by orders
 Select item_name, Count(distinct order_id) unique_orders
 from clean_orders
 Group By item_name
 Order By unique_orders Desc;
 
 -- What time do most orders come in
 Select  Case 
	When Extract(Hour From order_time) Between 4 And 11 Then "Morning"
	When Extract(Hour From order_time) Between 12 And 14 Then "Midday"
	When Extract(Hour From order_time) Between 15 And 18 Then "Evening"
	When Extract(Hour From order_time) Between 19 And 23 Then "Night"
	Else "Late Night"
End As OrderTime, Count(distinct order_id) No_of_orders
from clean_orders
Group By OrderTime;

-- Most popular category by number of items and orders
Select category, count(order_details_id) As no_of_items,
count(distinct order_id) unique_orders
from clean_orders
Group by category
Order By no_of_items Desc;

-- Top perfoming months by orders
Select case Month(order_date)
When 1 Then "January"
When 2 Then "February"
When 3 Then "March"
End As months,
count(distinct order_id) unique_orders
From clean_orders
Group By months
Order by unique_orders desc;

-- Revenue made by item name (menu)
Select item_name, (price * total_items) As revenue 
From (Select item_name, price,
count(order_details_id) As total_items
From clean_orders
Group By item_name, price)item_num
Order By revenue;

