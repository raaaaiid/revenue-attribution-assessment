select attribution_model, campaign_id, user_id, count(*)
from (
 select distinct attribution_model, campaign_id, user_id
 from {{ ref('fct_attributed_revenue') }} where campaign_id is not null
) x group by 1,2,3 having count(*) > 1
