with bounds as (
 select min(revenue_month) min_date, max(revenue_month) max_date from {{ ref('stg_portfolio_revenue') }}
), dates as (
 select unnest(generate_series(min_date, max_date, interval 1 day))::date as date_day from bounds
)
select date_day, year(date_day) as year, quarter(date_day) as quarter,
       month(date_day) as month_number, strftime(date_day, '%Y-%m') as year_month,
       date_trunc('month', date_day)::date as month_start
from dates
