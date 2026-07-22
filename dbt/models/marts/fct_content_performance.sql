select
  date_trunc('month', publish_date)::date as performance_month,
  channel,
  count(distinct content_id) as content_pieces,
  sum(views) as views,
  sum(clicks) as clicks,
  round(sum(clicks)::double / nullif(sum(views),0), 6) as click_through_rate,
  sum(case when is_missing_utm_source then 1 else 0 end) as missing_utm_source_records
from {{ ref('stg_content_performance') }}
group by 1,2
