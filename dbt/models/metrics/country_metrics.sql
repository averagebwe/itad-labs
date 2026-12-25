with grouped as (
    select
        country_iso3,
        country_name,
        is_comparison_country,
        count(*) as years_count,
        count(life_expectancy_years) as life_expectancy_values,
        count(gdp_per_capita_ppp) as gdp_values,
        count(*) filter (where life_expectancy_yoy_jump_flag) as jump_flag_years,
        min(year) as first_year,
        max(year) as last_year,
        arg_min(life_expectancy_years, year) as life_expectancy_start,
        arg_max(life_expectancy_years, year) as life_expectancy_end,
        arg_min(gdp_per_capita_ppp, year) as gdp_start,
        arg_max(gdp_per_capita_ppp, year) as gdp_end,
        arg_max(life_expectancy_yoy_jump_flag, year) as end_year_jump_flag
    from {{ ref('analysis_base') }}
    group by country_iso3, country_name, is_comparison_country
),

changes as (
    select
        *,
        life_expectancy_end - life_expectancy_start as life_expectancy_change,
        100.0 * (gdp_end / nullif(gdp_start, 0) - 1) as gdp_growth_pct
    from grouped
)

select *, rank() over (order by life_expectancy_change desc nulls last) as change_rank
from changes
order by change_rank, country_iso3
