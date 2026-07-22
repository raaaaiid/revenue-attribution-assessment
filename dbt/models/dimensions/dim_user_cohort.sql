select
  date_trunc('month', signup_date)::date as cohort_month,
  company_id,
  first_touch_attribution_channel as first_touch_channel,
  last_touch_attribution_channel as last_touch_channel,
  count(*) as users
from {{ ref('int_user_attribution') }}
group by 1,2,3,4
