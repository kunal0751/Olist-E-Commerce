CREATE TABLE olist (
    order_id                       VARCHAR(32)   NOT NULL,
    order_item_id                  INT           NOT NULL,
    customer_unique_id             VARCHAR(32),
    order_status                   VARCHAR(20),
    order_purchase_timestamp       TIMESTAMP,
    order_approved_at              TIMESTAMP,
    order_delivered_carrier_date   TIMESTAMP,
    order_delivered_customer_date  TIMESTAMP,
    order_estimated_delivery_date  TIMESTAMP,
    price                          NUMERIC(10,2),
    freight_value                  NUMERIC(10,2),
    product_category_name_english  VARCHAR(60),
    seller_id                      VARCHAR(32),
    review_score_mean              NUMERIC(4,2),
    review_count                   NUMERIC(6,0),
    customer_state                 VARCHAR(2),
    seller_state                   VARCHAR(2),
    payment_types                  VARCHAR(30),
    payment_installments_max       NUMERIC(6,0),
    product_weight_g               NUMERIC(10,2),
    product_photos_qty             NUMERIC(6,0),
    product_length_cm              NUMERIC(8,2),
    product_height_cm              NUMERIC(8,2),
    product_width_cm               NUMERIC(8,2),
    delivery_days                  NUMERIC(8,2),
    delivery_status                VARCHAR(10),
    purchase_year                  SMALLINT,
    purchase_month                 SMALLINT,
    PRIMARY KEY (order_id, order_item_id)
);

select * from olist;

-- 1. Total unique orders, customers, sellers aur total revenue (price) kitna hai?

SELECT 
	COUNT(DISTINCT order_id) AS total_orders, 
	COUNT(DISTINCT customer_unique_id) AS total_customers,
	COUNT(DISTINCT seller_id) AS total_sellers,
	SUM(price) AS total_revenue 
FROM olist;
-- 2.Har order_status ke kitne orders hain aur unka percentage kya hai?

select order_status,
count(DISTINCT order_id) as total_order
from olist
group by order_status
order by total_order desc;
-- 3.Kaun se top 20 customer states sabse zyada orders aur sabse zyada revenue laate hain?

select customer_state,
count(DISTINCT order_id) as total_order,
sum(price) as total_revenue
from olist
group by customer_state
order by total_revenue desc
limit 20;
-- 4.Top 10 product categories revenue ke hisaab se kaun si hain?
select product_category_name_english,
count(order_id) as total_item,
sum(price) as categories_revenue
from olist
group by product_category_name_english
order by categories_revenue desc
limit 15;

-- 5.Kaun sa payment type sabse zyada use hota hai aur har type ka average order value kya hai?
select payment_types,
count(order_id) as total_orders,
sum(price) as total_revenue
from olist
group by payment_types
order by total_revenue desc;

-- 6.Delivered orders ka average delivery time (days) kitna hai?
SELECT 
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days
FROM olist
WHERE order_status = 'delivered';

-- 7. Month-wise orders aur revenue ka trend kya hai (2017 vs 2018)?
select
purchase_year,
count(order_id) as total_order,
sum(price)as total_revenue
from olist
where purchase_year in (2017,2018)
group by purchase_year
order by purchase_year;

-- 8. Kaun se customer states mein late delivery rate sabse zyada hai?
select 
customer_state,
count(*)as total_delivered,
count(*) filter (where delivery_status ='Later') as late_order,
round(count(*)filter(where delivery_status ='Later')*100.0 / count(*), 2) as late_rate_pct
from olist
where order_status ='delivered'
group by customer_state
having count(*)>=100
order by late_rate_pct desc;

-- 9. Same-state vs cross-state orders mein average delivery days, freight aur late rate ka difference kya hai?
select
case
when customer_state = seller_state then 'same-state'
else 'cross-state'
end as route_type,
round(avg(delivery_days), 2) as avg_delivery_days,
round(avg(freight_value), 2) as avg_freight,
round(count(*)Filter (where delivery_status ='Later') *100.0 /count(*), 2) as late_rate_pct
from olist
where order_status ='delivered'
and customer_state  is not null
and seller_state is not null
group by route_type;
select * from olist;

-- 10. Kaun si categories mein (kam se kam 100 items) average review 4 se neeche hai?
select 
product_category_name_english,
count(*) as total_items,
round(avg(review_score_mean),2) as avg_review
from olist
group by product_category_name_english
having count(*)>=100
and avg(review_score_mean)<4
order by avg_review;

-- 11. Top 10 sellers revenue ke hisaab se kaun hain, aur unka average review kya hai?

SELECT 
    seller_id,
    COUNT(*) AS total_items,
    SUM(price) AS total_revenue,
    ROUND(AVG(review_score_mean), 2) AS avg_review
FROM olist
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;
-- 12. Kaun si categories mein freight, price ka sabse bada hissa hai (freight_value / price)?

select 
product_category_name_english,
count(*) as total_items,
round(sum(price),2) as total_price,
round(sum(freight_value),2) as total_freight,
round(sum(freight_value)*100.0 / sum(price),2) as freight_pct_of_price
from  olist
where product_category_name_english <> 'Unknown'
group by product_category_name_english
having count(*)>=100
order by freight_pct_of_price desc
limit 10;
-- 13. Price buckets (low, medium, high) ke hisaab se average installments kitne hain?

select
case
when price <50 then 'low(under 50)'
when price <=150 then 'Medium (50 to 150)'
else 'High (above 150)'
end as price_bucket,
count(*) as total_items,
round(avg(payment_installments_max),2) as avg_installment
from olist
group by price_bucket
order by min(price);
-- 14. Kitne customers ne ek se zyada order kiya (repeat customer rate)?

WITH customer_orders AS (
    SELECT 
        customer_unique_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM olist
    GROUP BY customer_unique_id
)
SELECT 
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE total_orders > 1) AS repeat_customers,
    ROUND(COUNT(*) FILTER (WHERE total_orders > 1) * 100.0 / COUNT(*), 2) AS repeat_rate_pct
FROM customer_orders;
-- 15. Estimated aur actual delivery date ka average gap state-wise kitna hai?

SELECT 
    customer_state,
    ROUND(AVG(order_estimated_delivery_date::date - order_delivered_customer_date::date), 2) AS avg_gap_days
FROM olist
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
GROUP BY customer_state
ORDER BY avg_gap_days;