select
  trim(user_id) as user_id,
  cast(signup_date as date) as signup_date,
  trim(company_id) as company_id,
  lower(nullif(trim(first_touch_channel), '')) as first_touch_channel,
  lower(nullif(trim(last_touch_channel), '')) as last_touch_channel,
  nullif(trim(first_touch_content_id), '') as first_touch_content_id,
  nullif(trim(last_touch_content_id), '') as last_touch_content_id,
  lower(nullif(trim(utm_source), '')) as utm_source,
  lower(nullif(trim(utm_medium), '')) as utm_medium,
  lower(nullif(trim(utm_campaign), '')) as utm_campaign,
  lower(nullif(trim(referral_source), '')) as referral_source
from {{ source('raw', 'user_signups') }}
