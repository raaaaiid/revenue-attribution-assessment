with revenue as (
 select attribution_model, campaign_id, sum(revenue_amount) as attributed_revenue,
        count(distinct user_id) as acquired_users
 from {{ ref('fct_attributed_revenue') }}
 where campaign_id is not null and campaign_quality='valid_campaign'
 group by 1,2
), models as (select * from (values ('last_touch'),('first_touch')) t(attribution_model))
select
 m.attribution_model,
 c.campaign_id,
 c.campaign_name,
 c.channel,
 c.target_company as company_id,
 c.budget,
 coalesce(r.attributed_revenue,0) as attributed_revenue,
 coalesce(r.acquired_users,0) as acquired_users,
 round(coalesce(r.attributed_revenue,0)/nullif(c.budget,0),4) as revenue_to_spend_ratio,
 round(c.budget/nullif(r.acquired_users,0),2) as cac
from models m cross join {{ ref('stg_campaign_metadata') }} c
left join revenue r on m.attribution_model=r.attribution_model and c.campaign_id=r.campaign_id
