with accepted as (
    select *
    from {{ ref('checked_records') }}
    where not (duplicate_key or country_out_of_scope or year_out_of_period
        or bad_indicator_label or value_out_of_range)
),

jumps as (
    -- Правило life_expectancy_yoy_jump: запись помечается, но не исключается.
    select source_row_id
    from (
        select
            source_row_id,
            value,
            try_cast(date as integer) as year,
            lag(try_cast(date as integer)) over w as prev_year,
            lag(value) over w as prev_value
        from accepted
        where indicator_id = 'SP.DYN.LE00.IN' and value is not null
        window w as (partition by countryiso3code order by try_cast(date as integer))
    )
    where prev_year = year - 1
        and abs(value - prev_value) > {{ var("max_life_expectancy_jump") }}
)

select
    countryiso3code as country_iso3,
    country_name,
    try_cast(date as integer) as year,
    indicator_id,
    indicator_name,
    value,
    value is null as quality_value_present_violated,
    source_row_id in (select source_row_id from jumps)
        as quality_life_expectancy_yoy_jump_violated,
    date '{{ var("source_ingested_on") }}' as ingested_on
from accepted
