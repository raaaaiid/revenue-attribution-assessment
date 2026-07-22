select
  trim(content_id) as content_id,
  trim(title) as title,
  lower(trim(channel)) as channel,
  cast(publish_date as date) as publish_date,
  cast(views as bigint) as views,
  cast(clicks as bigint) as clicks,
  lower(nullif(trim(utm_source), '')) as utm_source,
  lower(nullif(trim(utm_medium), '')) as utm_medium,
  lower(nullif(trim(utm_campaign), '')) as utm_campaign,
  case when nullif(trim(utm_source), '') is null then true else false end as is_missing_utm_source
from {{ source('raw', 'content_performance') }}
