-- Витрина содержит ровно одну строку на каждую пару «страна - год» из staging.
with expected as (
    select distinct country_iso3, year
    from {{ ref('staging') }}
    where indicator_id in ('SP.DYN.LE00.IN', 'NY.GDP.PCAP.PP.KD')
),

actual as (
    select country_iso3, year, count(*) as rows_count
    from {{ ref('country_year') }}
    group by country_iso3, year
)

select *
from expected
full join actual using (country_iso3, year)
where rows_count is distinct from 1
    or not exists (
        select 1 from expected as e
        where e.country_iso3 = actual.country_iso3 and e.year = actual.year
    )
