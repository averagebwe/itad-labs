-- Правило complete_country_indicator_year_grid: только сообщает (report_only).
{{ config(severity='warn') }}

select c.country_iso3, i.indicator_id, y.year
from {{ ref('ref_country') }} as c
cross join {{ ref('ref_indicator') }} as i
cross join generate_series({{ var("period_start") }}, {{ var("period_end") }}) as y(year)
where not exists (
    select 1 from {{ ref('raw_records') }} as r
    where r.countryiso3code = c.country_iso3
        and r.indicator_id = i.indicator_id
        and r.date = cast(y.year as varchar)
)
