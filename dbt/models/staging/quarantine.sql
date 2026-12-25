select
    source_row_id,
    indicator_id,
    indicator_name,
    country_id,
    country_name,
    countryiso3code,
    date,
    value_raw,
    unit,
    obs_status,
    "decimal",
    date '{{ var("source_ingested_on") }}' as ingested_on,
    concat_ws(';',
        case when country_out_of_scope then 'country_in_scope' end,
        case when bad_indicator_label then 'indicator_label_matches_id' end,
        case when duplicate_key then 'unique_business_key' end,
        case when value_out_of_range then 'value_in_plausible_range' end,
        case when year_out_of_period then 'year_in_period' end
    ) as quality_rule_ids,
    concat_ws('; ',
        case when country_out_of_scope then 'страна или её коды вне списка проекта' end,
        case when bad_indicator_label
            then 'код индикатора неизвестен или название не соответствует коду' end,
        case when duplicate_key then 'ключ страна-год-индикатор повторяется' end,
        case when value_out_of_range then 'значение вне допустимого диапазона индикатора' end,
        case when year_out_of_period then 'год не в формате ГГГГ или вне периода 2000-2022' end
    ) as quarantine_reason
from {{ ref('checked_records') }}
where duplicate_key or country_out_of_scope or year_out_of_period
    or bad_indicator_label or value_out_of_range
