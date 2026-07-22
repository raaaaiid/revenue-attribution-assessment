with monthly as (
 select attribution_model, attribution_channel, revenue_month, sum(revenue_amount) revenue
 from marts.fct_attributed_revenue group by 1,2,3
)
select *,
 round((revenue/lag(revenue) over(partition by attribution_model, attribution_channel order by revenue_month)-1)*100,2) mom_growth_pct,
 round(avg(revenue) over(partition by attribution_model, attribution_channel order by revenue_month rows between 2 preceding and current row),2) trailing_3m_average
from monthly order by 1,2,3;
