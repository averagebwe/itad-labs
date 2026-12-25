-- Каждая страна входит с одним весом.
select
    (select count(*) from {{ ref('analysis_base') }}) as records_count,
    count(*) as countries_count,
    count(life_expectancy_change) as change_count,
    count(gdp_growth_pct) as growth_count,
    avg(life_expectancy_change) as avg_change,
    median(life_expectancy_change) as median_change,
    avg(gdp_growth_pct) as avg_growth_pct,
    median(gdp_growth_pct) as median_growth_pct
from {{ ref('country_metrics') }}
