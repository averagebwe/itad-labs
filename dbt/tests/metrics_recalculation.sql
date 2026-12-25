-- Независимый пересчёт обеих метрик через CASE по граничным годам.
with recalculated as (
    select
        country_iso3,
        sum(case when year = {{ var("period_end") }} then life_expectancy_years
                 when year = {{ var("period_start") }} then -life_expectancy_years end) as change,
        100.0 * (sum(case when year = {{ var("period_end") }} then gdp_per_capita_ppp end)
            / sum(case when year = {{ var("period_start") }} then gdp_per_capita_ppp end) - 1)
            as growth
    from {{ ref('country_year') }}
    group by country_iso3
)

select *
from {{ ref('country_metrics') }} as m
full join recalculated as r using (country_iso3)
where m.life_expectancy_change is null
    or r.change is null
    or abs(m.life_expectancy_change - r.change) > 1e-6
    or m.gdp_growth_pct is null
    or r.growth is null
    or abs(m.gdp_growth_pct - r.growth) > 1e-6
