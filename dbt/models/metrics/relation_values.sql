select
    country_iso3,
    year,
    period_group,
    is_comparison_country,
    life_expectancy_years,
    gdp_per_capita_ppp,
    life_expectancy_yoy_jump_flag
from {{ ref('analysis_base') }}
where life_expectancy_years is not null and gdp_per_capita_ppp is not null
order by country_iso3, year
