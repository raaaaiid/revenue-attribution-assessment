select
  trim(user_id) as user_id,
  trim(company_id) as company_id,
  strptime(revenue_month, '%Y-%m')::date as revenue_month,
  cast(revenue_amount as decimal(18,2)) as revenue_amount,
  lower(trim(revenue_type)) as revenue_type,
  row_number() over () as revenue_record_id
from {{ source('raw', 'portfolio_revenue') }}
