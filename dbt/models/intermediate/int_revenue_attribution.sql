with revenue as (
  select * from {{ ref('stg_portfolio_revenue') }}
), users as (
  select * from {{ ref('int_user_attribution') }}
), stitched as (
  select
    r.revenue_record_id,
    r.user_id,
    r.company_id,
    r.revenue_month,
    r.revenue_amount,
    r.revenue_type,
    u.signup_date,
    date_trunc('month', u.signup_date)::date as signup_cohort_month,
    u.campaign_id,
    u.campaign_name,
    u.utm_campaign,
    u.campaign_quality,
    u.attribution_quality,
    'last_touch' as attribution_model,
    u.last_touch_attribution_channel as attribution_channel,
    u.last_touch_content_id as content_id
  from revenue r join users u using(user_id, company_id)
  union all
  select
    r.revenue_record_id,
    r.user_id,
    r.company_id,
    r.revenue_month,
    r.revenue_amount,
    r.revenue_type,
    u.signup_date,
    date_trunc('month', u.signup_date)::date as signup_cohort_month,
    u.campaign_id,
    u.campaign_name,
    u.utm_campaign,
    u.campaign_quality,
    u.attribution_quality,
    'first_touch' as attribution_model,
    u.first_touch_attribution_channel as attribution_channel,
    u.first_touch_content_id as content_id
  from revenue r join users u using(user_id, company_id)
)
select * from stitched
