use new_schema;
describe projects;
-- temporary displays the epoch time
-- q1
SELECT
    FROM_UNIXTIME(created_at) AS created_at_dt,
    FROM_UNIXTIME(deadline)  AS deadline_dt,
    FROM_UNIXTIME(updated_at) AS updated_at_dt,
    FROM_UNIXTIME(state_changed_at) AS state_changed_at_dt,
    FROM_UNIXTIME(launched_at) AS launched_at_dt,
    FROM_UNIXTIME(successful_at) AS successful_dt
FROM projects;

ALTER TABLE projects
ADD COLUMN created_at_dt DATETIME,
ADD COLUMN deadline_dt DATETIME,
ADD COLUMN updated_at_dt DATETIME,
ADD COLUMN state_changed_at_dt DATETIME,
ADD COLUMN launched_at_dt DATETIME,
ADD COLUMN successful_dt DATETIME;

UPDATE projects
SET
    created_at_dt       = FROM_UNIXTIME(created_at),
    deadline_dt         = FROM_UNIXTIME(deadline),
    updated_at_dt       = FROM_UNIXTIME(updated_at),
    state_changed_at_dt = FROM_UNIXTIME(state_changed_at),
    launched_at_dt      = FROM_UNIXTIME(launched_at),
    successful_dt       = FROM_UNIXTIME(successful_at);
    SET SQL_SAFE_UPDATES = 0;
    
    -- identifying the null values form the column successful_at
    
    SELECT
    COUNT(*) AS total_rows,
    SUM(created_at = 0 OR created_at IS NULL) AS bad_created_at,
    SUM(deadline = 0 OR deadline IS NULL) AS bad_deadline,
    SUM(updated_at = 0 OR updated_at IS NULL) AS bad_updated_at,
    SUM(state_changed_at = 0 OR state_changed_at IS NULL) AS bad_state_changed_at,
    SUM(launched_at = 0 OR launched_at IS NULL) AS bad_launched_at,
    SUM(successful_at = 0 OR successful_at IS NULL) AS bad_successful_at
FROM projects;

SET SQL_SAFE_UPDATES = 0;

-- replacing empty cells to null
UPDATE projects
SET
    created_at_dt = CASE
        WHEN created_at > 0 THEN FROM_UNIXTIME(created_at)
        ELSE NULL
    END,
    deadline_dt = CASE
        WHEN deadline > 0 THEN FROM_UNIXTIME(deadline)
        ELSE NULL
    END,
    updated_at_dt = CASE
        WHEN updated_at > 0 THEN FROM_UNIXTIME(updated_at)
        ELSE NULL
    END,
    state_changed_at_dt = CASE
        WHEN state_changed_at > 0 THEN FROM_UNIXTIME(state_changed_at)
        ELSE NULL
    END,
    launched_at_dt = CASE
        WHEN launched_at > 0 THEN FROM_UNIXTIME(launched_at)
        ELSE NULL
    END,
    successful_dt = CASE
        WHEN successful_at > 0 THEN FROM_UNIXTIME(successful_at)
        ELSE NULL
    END;

SET SQL_SAFE_UPDATES = 1;

select * from projects;

-- Q2 calender table

create table calendar_table(
calendar_date DATE PRIMARY KEY,
    year INT,
    month_no INT,
    month_fullname VARCHAR(20),
    quarter VARCHAR(2),
    yearmonth VARCHAR(10),
    weekday_no INT,
    weekday_name VARCHAR(20),
    financial_month VARCHAR(5),
    financial_quarter VARCHAR(5)
);

INSERT INTO calendar_table (
    calendar_date,
    year,
    month_no,
    month_fullname,
    quarter,
    yearmonth,
    weekday_no,
    weekday_name,
    financial_month,
    financial_quarter
)
SELECT
    d.calendar_date,

    YEAR(d.calendar_date) AS year,
    MONTH(d.calendar_date) AS month_no,
    MONTHNAME(d.calendar_date) AS month_fullname,
    CONCAT('Q', QUARTER(d.calendar_date)) AS quarter,
    DATE_FORMAT(d.calendar_date, '%Y-%b') AS yearmonth,
    WEEKDAY(d.calendar_date) + 1 AS weekday_no,
    DAYNAME(d.calendar_date) AS weekday_name,

CASE
WHEN MONTH(d.calendar_date) >= 4
THEN CONCAT('FM', MONTH(d.calendar_date) - 3)
ELSE
	CONCAT('FM', MONTH(d.calendar_date) + 9)
    END AS financial_month,

CASE
	WHEN MONTH(d.calendar_date) BETWEEN 4 AND 6 THEN 'FQ-1'
	WHEN MONTH(d.calendar_date) BETWEEN 7 AND 9 THEN 'FQ-2'
	WHEN MONTH(d.calendar_date) BETWEEN 10 AND 12 THEN 'FQ-3'
	ELSE 'FQ-4'
    END AS financial_quarter

FROM (
    SELECT DISTINCT DATE(created_at_dt) AS calendar_date
    FROM projects
    WHERE created_at_dt IS NOT NULL) d
LEFT JOIN calendar_table c
    ON d.calendar_date = c.calendar_date
WHERE c.calendar_date IS NULL;

-- displaying temporary calendat_data

select created_at_dt, year(created_at_dt) as year,
month(created_at_dt) as month,
monthname(created_at_dt) as month_name,
concat('Q',quarter(created_at_dt)) as Quarter,
date_format(created_at_dt,'%Y,%M')as yearmonth,
weekday(created_at_dt)as week_day_number,
dayname(created_at_dt) as week_day_name,
CASE
WHEN MONTH(created_at_dt) >= 4
THEN CONCAT('FM', MONTH(created_at_dt) - 3)
ELSE
CONCAT('FM', MONTH(created_at_dt) + 9)
END AS financial_month,
CASE
WHEN MONTH(created_at_dt) BETWEEN 4 AND 6 THEN 'FQ-1'
WHEN MONTH(created_at_dt) BETWEEN 7 AND 9 THEN 'FQ-2'
WHEN MONTH(created_at_dt) BETWEEN 10 AND 12 THEN 'FQ-3'
	ELSE 'FQ-4'
END AS financial_quarter
from projects;

select * from calendar_table;

-- Q3
-- loading all the datasets and adding primary key

alter table projects
add primary key (ProjectID);

select * from crowdfunding_category1;

describe crowdfunding_category1;
alter table crowdfunding_category1 change ï»¿id category_id int primary key; 

select * from crowdfunding_creator1;

describe projects;

alter table crowdfunding_creator1
drop column chosen_currency;

alter table crowdfunding_creator1 change ï»¿id creator_id int primary key; 

select * from crowdfunding_location;

alter table crowdfunding_location
add primary key (id);

-- adding foreign keys to the category table

alter table projects
add constraint fk_projects_category
foreign key (category_id)
references crowdfunding_category1(category_id);

-- cleaning the category table

select * from projects
where category_id not in (select category_id from crowdfunding_category1);

update projects
set category_id = NULL
where category_id not in (select category_id from crowdfunding_category1);

-- cleaning the creator table

ALTER TABLE crowdfunding_creator1
MODIFY creator_id INT;

CREATE INDEX idx_creator_creator_id
ON crowdfunding_creator1 (creator_id);

INSERT INTO crowdfunding_creator1 (creator_id)
SELECT DISTINCT p.creator_id
FROM projects p
LEFT JOIN crowdfunding_creator1 c
  ON p.creator_id = c.creator_id
WHERE p.creator_id IS NOT NULL
  AND c.creator_id IS NULL
LIMIT 10000;

-- validating the creator table

SELECT COUNT(*)
FROM projects p
LEFT JOIN crowdfunding_creator1 c
  ON p.creator_id = c.creator_id
WHERE c.creator_id IS NULL;

-- adding foreign keys to the creator table

alter table projects
add constraint fk_projects_creator
foreign key  (creator_id)
references crowdfunding_creator1(creator_id);

-- adding foreign keys to the location table

alter table projects
add constraint fk_projects_location
foreign key(location_id)
references crowdfunding_location(id);

-- adding foreign keys to the calendar table

alter table projects
add column created_at_date date;

update projects
set created_at_date = date(created_at_dt)
where created_at_dt is not null;

SET SQL_SAFE_UPDATES = 0;

alter table projects
add constraint fk_projects_calendar
foreign key (created_at_date)
references calendar_table(calendar_date);








