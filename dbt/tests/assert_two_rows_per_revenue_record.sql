select revenue_record_id, count(*) as model_rows
from {{ ref('fct_attributed_revenue') }}
group by 1 having count(*) <> 2
