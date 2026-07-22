with cohort as (
 select attribution_model, attribution_channel, signup_cohort_month, revenue_month,
        date_diff('month', signup_cohort_month, revenue_month) months_since_signup,
        sum(revenue_amount) revenue
 from marts.fct_attributed_revenue group by 1,2,3,4,5
), baseline as (
 select attribution_model, attribution_channel, signup_cohort_month,
        max(case when months_since_signup=0 then revenue end) month_0_revenue
 from cohort group by 1,2,3
)
select c.attribution_model, c.attribution_channel, c.signup_cohort_month,
       c.months_since_signup, round(c.revenue,2) revenue,
       round(c.revenue/nullif(b.month_0_revenue,0),4) revenue_retention_rate
from cohort c join baseline b using(attribution_model, attribution_channel, signup_cohort_month)
where c.months_since_signup between 0 and 12
order by 1,2,3,4;
