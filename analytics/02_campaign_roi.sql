select attribution_model, campaign_id, campaign_name, channel, company_id,
       budget, round(attributed_revenue,2) attributed_revenue,
       revenue_to_spend_ratio, acquired_users, cac,
       dense_rank() over(partition by attribution_model order by revenue_to_spend_ratio desc nulls last) efficiency_rank
from marts.fct_campaign_roi
order by attribution_model, efficiency_rank;
