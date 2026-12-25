-- Витрина ЛР № 4: одна строка на страну и год.
select
    country_iso3,
    country_name,
    year,
    case when year <= {{ var("period_split_year") }}
        then '{{ var("period_start") }}-{{ var("period_split_year") }}'
        else '{{ var("period_split_year") + 1 }}-{{ var("period_end") }}'
    end as period_group,
    country_iso3 = '{{ var("comparison_country") }}' as is_comparison_country,
    max(value) filter (where indicator_id = 'SP.DYN.LE00.IN') as life_expectancy_years,
    max(value) filter (where indicator_id = 'NY.GDP.PCAP.PP.KD') as gdp_per_capita_ppp,
    bool_or(quality_value_present_violated)
        filter (where indicator_id = 'SP.DYN.LE00.IN') as life_expectancy_missing_flag,
    bool_or(quality_value_present_violated)
        filter (where indicator_id = 'NY.GDP.PCAP.PP.KD') as gdp_per_capita_missing_flag,
    bool_or(quality_life_expectancy_yoy_jump_violated)
        filter (where indicator_id = 'SP.DYN.LE00.IN') as life_expectancy_yoy_jump_flag
from {{ ref('staging') }}
where indicator_id in ('SP.DYN.LE00.IN', 'NY.GDP.PCAP.PP.KD')
group by country_iso3, country_name, year
order by country_iso3, year
