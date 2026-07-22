with users as (
  select * from {{ ref('stg_user_signups') }}
), campaigns as (
  select utm_campaign, campaign_id, campaign_name, channel as campaign_channel, target_company
  from {{ ref('stg_campaign_metadata') }}
), enriched as (
  select
    u.*,
    c.campaign_id,
    c.campaign_name,
    c.campaign_channel,
    c.target_company,
    case
      when u.utm_campaign is null then 'missing_campaign'
      when c.campaign_id is null then 'unknown_campaign'
      when c.target_company <> u.company_id then 'campaign_company_mismatch'
      else 'valid_campaign'
    end as campaign_quality,
    case
      when u.first_touch_channel is null then 'unattributed'
      else u.first_touch_channel
    end as first_touch_attribution_channel,
    case
      when u.last_touch_channel is not null then u.last_touch_channel
      when u.utm_source is not null then u.utm_source
      when u.referral_source is not null then 'referral'
      else 'unattributed'
    end as last_touch_attribution_channel,
    case
      when u.first_touch_channel is null and u.last_touch_channel is null and u.utm_source is null and u.referral_source is null then 'missing_all_attribution'
      when u.first_touch_channel <> u.last_touch_channel then 'first_last_conflict'
      when u.referral_source is not null and coalesce(u.utm_source, '') <> 'referral' then 'referral_utm_conflict'
      when u.utm_source is null then 'missing_utm_source'
      else 'clean'
    end as attribution_quality
  from users u
  left join campaigns c on u.utm_campaign = c.utm_campaign
)
select * from enriched
