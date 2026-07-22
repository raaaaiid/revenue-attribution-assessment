with spend as (
  select channel, target_company company_id, sum(budget) spend
  from staging.stg_campaign_metadata group by 1,2
), acquisitions as (
  select attribution_model, attribution_channel channel, company_id, count(distinct user_id) acquired_users
  from marts.fct_attributed_revenue
  where revenue_month = date_trunc('month', signup_date)::date
  group by 1,2,3
)
select a.attribution_model, a.channel, a.company_id, coalesce(s.spend,0) spend,
       a.acquired_users, round(coalesce(s.spend,0)/nullif(a.acquired_users,0),2) cac
from acquisitions a left join spend s using(channel, company_id)
order by 1,3,cac nulls last;
