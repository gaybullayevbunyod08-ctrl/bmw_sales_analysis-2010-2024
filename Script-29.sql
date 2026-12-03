--These codes are analytical codes for BMW sales from 2010 to 2024.

--1-model analiysis

--Which BMW model sold the most?
--Qaysi BMW modeli eng ko'p sotilgan?
SELECT 
	model,
	SUM(sales_volume) AS soni
FROM bmw_sales
GROUP BY model
ORDER BY soni DESC
LIMIT 1;

--Which model has the highest average price?
--Qaysi modelning o'rtacha narxi yuqori?
SELECT 
	model,
	round(AVG(price_usd),3) AS ortacha_narxi
FROM bmw_sales
GROUP BY model
ORDER BY ortacha_narxi DESC
LIMIT 1;

--What is each model's share of total sales?
--Har bir modelning sotuvdagi ulushi qancha?
SELECT 
    model,
    SUM(price_usd * sales_volume) AS jami_savdo,
    ROUND(
        SUM(price_usd * sales_volume) * 100.0 /
        SUM(SUM(price_usd * sales_volume)) OVER (),
        2
    ) AS model_ulushi_foiz
FROM bmw_sales
GROUP BY model
ORDER BY model_ulushi_foiz DESC;

--2-Regional analysis

--in which region is the sales volume high
--qaysi hududda sotuv hajmi yuqori

SELECT 
	region,
	SUM(sales_volume) AS sotuv_hajmi
FROM bmw_sales
GROUP BY region
ORDER BY sotuv_hajmi DESC
LIMIT 1;

--average price by region
--hududlar boyicha ortacha narx

SELECT 
	region,
	round(AVG(price_usd),3) AS ortacha_narxla
FROM bmw_sales
GROUP BY region;

--the most popular model in each region
--har bir hududdagi eng mashxur model

SELECT 
	region,
	model,
    sotuv_soni
FROM (
	SELECT 
		region,
		model,
		sum(sales_volume) AS sotuv_soni,
		row_number() OVER(PARTITION BY region ORDER BY SUM(sales_volume)DESC) AS orin
	FROM bmw_sales 
	GROUP BY region, model
)
WHERE orin = 1;

--Price comparison by region
--hududlar bo'yicha narx taqqoslash

SELECT 
	region,
	round(AVG(price_usd)::NUMERIC, 2) AS avg_price,
	MIN(price_usd) AS min_price,
	MAX(price_usd) AS max_price
FROM bmw_sales
GROUP BY region
ORDER BY avg_price DESC;

--3-Time analysis

--Change in sales from 2010 to 2024
--2010–2024 yillarda sotuv o'zgarishi

SELECT
    "year",
    SUM(price_usd * sales_volume) AS jami_tushum,
    SUM(sales_volume) AS jami_soni,
    ROUND(
        SUM(price_usd * sales_volume) * 100.0 /
        SUM(SUM(price_usd * sales_volume)) OVER(),
        2
    ) AS yillik_tushum_foizi
FROM bmw_sales
GROUP BY "year"
ORDER BY "year";

--Best-selling year
--Eng yaxshi sotuv yili

SELECT
	"year",
	SUM(sales_volume) AS sotuv_soni,
	SUM(price_usd) AS sotuv_summasi
FROM bmw_sales 
GROUP BY "year"
ORDER BY sotuv_soni DESC, sotuv_summasi DESC
LIMIT 1;

-- Annual Sales Performance Analysis
-- Sotuv soni va jami tushum bo'yicha eng yuqori natijaga erishgan yillarni aniqlash

WITH yearly_sales AS (
    SELECT
        "year",
        SUM(sales_volume) AS sotuv_soni,
        SUM(price_usd) AS sotuv_summasi
    FROM bmw_sales
    GROUP BY "year"
),
best_volume AS (
    SELECT *
    FROM yearly_sales
    ORDER BY sotuv_soni DESC
    LIMIT 1
),
best_revenue AS (
    SELECT *
    FROM yearly_sales
    ORDER BY sotuv_summasi DESC
    LIMIT 1
)
SELECT
    'Eng ko‘p avtomobil sotilgan yil' AS natija,
    "year",
    sotuv_soni,
    sotuv_summasi
FROM best_volume

UNION ALL

SELECT
    'Eng ko‘p tushum olingan yil',
    "year",
    sotuv_soni,
    sotuv_summasi
FROM best_revenue;

--Annual growth percentage
--Yillik o'sish foizi

WITH yearly_sales AS (
    SELECT
        "year",
        SUM(price_usd * sales_volume) AS jami_tushum,
        SUM(sales_volume) AS jami_soni
    FROM bmw_sales
    GROUP BY "year"
)
SELECT
    "year",
    jami_tushum,
    jami_soni,

    ROUND(
        jami_tushum * 100.0 /
        SUM(jami_tushum) OVER (),
        2
    ) AS yillik_tushum_foizi,

    ROUND(
        (jami_tushum - LAG(jami_tushum) OVER (ORDER BY "year")) * 100.0 /
        NULLIF(LAG(jami_tushum) OVER (ORDER BY "year"), 0),
        2
    ) AS yillik_osish_foizi

FROM yearly_sales
ORDER BY "year";

--Revenue by year
--Yillar bo'yicha daromad

SELECT 
	"year",
	SUM(sales_volume * price_usd) AS yillik_daromad
FROM bmw_sales 
GROUP BY "year"
ORDER BY "year";

--4-Revenue Analysis

--gross profit
--Umumiy daromad

SELECT 
	SUM(price_usd * sales_volume) AS umumiy_daromad
FROM bmw_sales;

--Average selling price
--O'rtacha sotuv narxi

SELECT 
	round(AVG(price_usd)) AS ortacha_sotuv_narxi
FROM bmw_sales;



--The model that generated the most revenue
--Eng ko'p daromad keltirgan model

SELECT
	model,
	SUM(price_usd * sales_volume) AS umumiy_daromad
FROM bmw_sales
GROUP BY model
ORDER BY umumiy_daromad DESC
LIMIT 1;

--The most profitable area
--Eng daromadli hudud

SELECT
	region,
	SUM(price_usd * sales_volume) AS umumiy_daromad
FROM bmw_sales
GROUP BY region
ORDER BY umumiy_daromad DESC
LIMIT 1;






