select
  trim(campaign_id) as campaign_id,
  trim(campaign_name) as campaign_name,
  lower(trim(channel)) as channel,
  trim(target_company) as target_company,
  cast(budget as decimal(18,2)) as budget,
  cast(start_date as date) as start_date,
  cast(end_date as date) as end_date,
  lower(nullif(trim(utm_campaign), '')) as utm_campaign
from {{ source('raw', 'campaign_metadata') }}
