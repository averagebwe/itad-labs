with grouped as (
    select
        country_iso3,
        period_group,
        count(*) as years_count,
        count(life_expectancy_years) as life_expectancy_values,
        count(gdp_per_capita_ppp) as gdp_values,
        count(*) filter (where life_expectancy_yoy_jump_flag) as jump_flag_years,
        min(year) as first_year,
        max(year) as last_year,
        arg_min(life_expectancy_years, year) as life_expectancy_start,
        arg_max(life_expectancy_years, year) as life_expectancy_end,
        arg_min(gdp_per_capita_ppp, year) as gdp_start,
        arg_max(gdp_per_capita_ppp, year) as gdp_end
    from {{ ref('analysis_base') }}
    group by country_iso3, period_group
)

select
    *,
    life_expectancy_end - life_expectancy_start as life_expectancy_change,
    100.0 * (gdp_end / nullif(gdp_start, 0) - 1) as gdp_growth_pct
from grouped
order by country_iso3, period_group
