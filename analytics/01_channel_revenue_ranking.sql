select attribution_model, attribution_channel,
       round(sum(revenue_amount),2) as attributed_revenue,
       count(distinct user_id) as users,
       round(sum(revenue_amount)/nullif(count(distinct user_id),0),2) as revenue_per_user,
       dense_rank() over(partition by attribution_model order by sum(revenue_amount) desc) as revenue_rank
from marts.fct_attributed_revenue
group by 1,2
order by 1, revenue_rank, 2;
