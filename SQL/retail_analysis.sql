use retail_analytics;
drop view analyst_orders;


create view order_view as 
select 
`Order ID` as order_id,
str_to_date(`Order Date`, '%d-%m-%Y') as order_date,
str_to_date(`Ship Date`, '%d-%m-%Y') as ship_date,
`Customer ID` as customer_id,
Segment as segment,
Market as market,
City as city,
State as state,
Country as country,
Region as region,
Category as category,
`Sub-Category` as sub_category,
`Product ID` as product_id,
CAST(Sales as decimal(10,2)) as sales,
CAST(Profit AS DECIMAL(10,2)) AS profit,
CAST(Discount AS DECIMAL(5,2)) AS discount,
Quantity as quantity,
CAST(`Shipping Cost` AS DECIMAL(10,2)) AS shipping_cost
from orders;

select * from order_view;

-- sales vs profit

select 
date_format(order_date, '%Y-%m') as month,
round(sum(sales),2) as total_sales,
round(sum(profit),2) as total_profit,
round((sum(profit) / sum(sales))*100,2) as profit_pct
from order_view
group by month
order by month;

-- we figured that 4 months i.e March, May, June, November showing trend of increasing sales but decreasing profit%
-- we will now investigate futher more regarding the decrement in profit percentage

select 
date_format(order_date, '%m') as month,
round(avg(discount),3) as avg_discount,
round((sum(shipping_cost) / sum(sales))*100,2) as shipping_cost_pct,
round((sum(profit) / sum(sales))*100,2) as profit_percentage
from order_view
-- where date_format(order_date, '%m') in (3,5,6,11)
group by month
order by month;

-- conclusion is that my hypothesis about discount is wrong, Shipping cost is the reason for declining profit% but not the only reason with discount being secondary driver
-- lets go deep and understand where shipping cost and discount is hurting the most

SELECT
  Market,
  round(sum(sales), 2) AS total_sales,
  round(sum(profit), 2) AS total_profit,
  round(sum(shipping_cost), 2) AS total_shipping_cost,
  round(sum(shipping_cost) / sum(sales) * 100, 2) AS shipping_cost_pct,
  round(sum(profit) / sum(sales) * 100, 2) AS profit_pct,
  round(avg(discount),3) as avg_discount
from order_view
group by Market
order by shipping_cost_pct desc;



-- canada is breaking the pattern(i.e High_shippment_cost = Lower_profit)
-- canada have highest profit percentage despite of having higher shipping cost which is almost 2-2.5 times the profit% of other markets

SELECT
  Market,
  round(avg(sales), 2) as avg_sales_per_order,
  round(avg(profit), 2) as avg_profit_per_order,
  round(avg(discount), 3) as avg_discount,
  round(avg(shipping_cost), 2) as avg_shipping_cost
from order_view
where Market in ('Canada', 'Africa')
group by  Market;


SELECT 
  Category,
  ROUND(SUM(sales), 2) AS total_sales,
  ROUND(SUM(profit), 2) AS total_profit,
  ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM order_view
GROUP BY Category
ORDER BY profit_margin_pct DESC;

SELECT 
  Market,
  Category,
  ROUND(SUM(sales), 2) AS total_sales,
  ROUND(SUM(profit), 2) AS total_profit,
  ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM order_view
GROUP BY Market, Category
ORDER BY Market, profit_margin_pct DESC;


SELECT 
    ao.Market,
    ao.Category,
    ROUND(SUM(ao.sales), 2) AS total_sales,
    ROUND(SUM(ao.sales) / mt.market_total * 100, 2) AS pct_of_market_sales
FROM order_view ao
JOIN (
    SELECT 
        Market, 
        SUM(sales) AS market_total
    FROM order_view
    GROUP BY Market
) mt ON ao.Market = mt.Market
GROUP BY ao.Market, ao.Category, mt.market_total
ORDER BY ao.Market, pct_of_market_sales DESC;












SELECT 
    Market,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM order_view
WHERE Market IN ('Canada', 'Africa')
GROUP BY Market, sub_category
ORDER BY Market, profit_margin_pct ASC;

SELECT 
    ROUND(SUM(CASE WHEN `sub_category` = 'Chairs' THEN sales ELSE 0 END), 2) 
        AS chairs_sales_africa,
        
    ROUND(SUM(sales), 2) 
        AS total_sales_africa,
        
    ROUND(
        SUM(CASE WHEN `sub_category` = 'Chairs' THEN sales ELSE 0 END) 
        / SUM(sales) * 100, 
        2
    ) AS chairs_pct_of_africa_sales

FROM order_view
WHERE Market = 'Africa';


