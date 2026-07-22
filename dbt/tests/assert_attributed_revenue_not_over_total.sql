with total as (select sum(revenue_amount) amount from {{ ref('stg_portfolio_revenue') }}),
attributed as (
 select attribution_model, sum(revenue_amount) amount
 from {{ ref('fct_attributed_revenue') }} group by 1
)
select a.* from attributed a cross join total t where a.amount > t.amount
