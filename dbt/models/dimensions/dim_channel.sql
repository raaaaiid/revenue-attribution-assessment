select * from (values
 ('youtube','paid_or_owned_content'),('twitter','paid_or_owned_content'),
 ('instagram','paid_or_owned_content'),('newsletter','owned_content'),
 ('podcast','owned_content'),('blog','owned_content'),
 ('organic','earned'),('referral','earned'),('unattributed','unknown')
) as t(channel, channel_group)
