-- Критические правила качества ЛР № 3: true означает нарушение.
{{ config(materialized='ephemeral') }}

select
    r.*,
    count(*) over (partition by r.countryiso3code, r.date, r.indicator_id) > 1
        as duplicate_key,
    not exists (
        select 1 from {{ ref('ref_country') }} as c
        where c.country_iso3 = r.countryiso3code and c.country_id = r.country_id
    ) as country_out_of_scope,
    coalesce(
        not regexp_matches(r.date, '^[0-9]{4}$')
        or r.date not between '{{ var("period_start") }}' and '{{ var("period_end") }}',
        true
    ) as year_out_of_period,
    not exists (
        select 1 from {{ ref('ref_indicator') }} as i
        where i.indicator_id = r.indicator_id and i.expected_name = r.indicator_name
    ) as bad_indicator_label,
    exists (
        select 1 from {{ ref('ref_indicator') }} as i
        where i.indicator_id = r.indicator_id
            and (r.value < i.min_value or r.value > i.max_value)
    ) as value_out_of_range
from {{ ref('raw_records') }} as r
