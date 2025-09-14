# Зміна формату дати
ALTER TABLE cleaned_global_data
MODIFY COLUMN date DATE;

# Додавання тимчасової колонки з типом DATE
ALTER TABLE usa_cleaned
ADD COLUMN date_temp DATE;

# Оновлення нової колонки
SET SQL_SAFE_UPDATES = 0;
UPDATE usa_cleaned SET date_temp = STR_TO_DATE(date, '%d.%m.%y');
SET SQL_SAFE_UPDATE = 1;

select * from usa_cleaned;

# Видалення старого стовпця і переймування нового
ALTER TABLE usa_cleaned 
DROP COLUMN date;

ALTER TABLE usa_cleaned
CHANGE COLUMN date_temp date DATE;

# Загальна статистика по країнах
CREATE VIEW vw_global_country_summary AS 
SELECT
    country_region AS country,
    MAX(date) AS last_update,
    SUM(confirmed) AS total_confirmed,
    SUM(deaths) AS total_deaths,
    SUM(recovered) AS total_recovered
FROM cleaned_global_data
GROUP BY country_region;

# Щоденна глобальна динаміка
 CREATE VIEW vw_dlobal_daily_trend AS
 SELECT
     date,
     SUM(new_confirmed) AS new_cases,
     SUM(new_deaths) AS new_deaths,
     SUM(new_recovered) AS new_recovered
FROM cleaned_global_data
GROUP BY date
ORDER BY date;

# Статистика по штатах США
CREATE VIEW vw_usa_state_summary AS
SELECT
    province_state AS state,
    MAX(date) AS last_update,
    SUM(confirmed) AS total_confirmed,
    SUM(deaths) AS total_deaths
FROM usa_cleaned
GROUP BY province_state;

# Щоденна динаміка по США
CREATE VIEW vw_usa_daily_trend AS 
SELECT
    date, 
    SUM(new_confirmed) AS new_cases,
    SUM(new_deaths) AS new_deaths
FROM usa_cleaned
GROUP BY date
ORDER BY date;

# Топ 10 країн за кількістю підтверджених випадків
CREATE VIEW vw_top_10_countries AS
SELECT 
    country_region AS country,
    SUM(confirmed) AS total_confirmed,
    SUM(deaths) AS total_deaths
FROM cleaned_global_data
GROUP BY country_region
ORDER BY total_confirmed DESC
LIMIT 10;

# Тренд по кожному штату США
 CREATE VIEW vw_state_daily_trends AS
 SELECT
     date,
     province_state AS state,
     SUM(new_confirmed) AS new_cases,
     SUM(new_deaths) AS new_deaths
FROM usa_cleaned
GROUP BY date, province_state
ORDER BY state, date;

# Завантаження таблиць
SHOW VARIABLES LIKE 'secure_file_priv';

SELECT * 
FROM vw_dlobal_daily_trend
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/my_data3.csv'
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n';

SELECT * 
FROM vw_global_country_summary
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/my_data.csv'
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n';

SELECT * 
FROM vw_state_daily_trends
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/my_data.csv'
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n';

SELECT * 
FROM vw_top_10_countries
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/my_data.csv'
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n';

SELECT * 
FROM vw_usa_daily_trend
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/my_data.csv'
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n';

SELECT * 
FROM vw_usa_state_summary
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/my_data.csv'
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n';