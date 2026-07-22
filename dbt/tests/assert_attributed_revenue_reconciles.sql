with total as (select round(sum(revenue_amount),2) amount from {{ ref('stg_portfolio_revenue') }}),
attributed as (
 select attribution_model, round(sum(revenue_amount),2) amount
 from {{ ref('fct_attributed_revenue') }} group by 1
)
select a.attribution_model, a.amount, t.amount as source_amount
from attributed a cross join total t where a.amount <> t.amount
