-- Коэффициенты Пирсона из ЛР № 7.
select
    'levels' as correlation_kind,
    count(*) as pairs_count,
    corr(gdp_per_capita_ppp, life_expectancy_years) as correlation
from {{ ref('relation_values') }}
union all
select
    'country_changes',
    count(*),
    corr(gdp_growth_pct, life_expectancy_change)
from {{ ref('country_metrics') }}
