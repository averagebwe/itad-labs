-- Разворачивает JSON в строки «страна - год - индикатор» (ЛР № 3).
{{ config(materialized='ephemeral') }}

with records as (
    select row_number() over () as source_row_id, r
    from (
        select unnest(from_json(json_extract(content, '$[1]'), '["JSON"]')) as r
        from {{ source('raw', 'world_bank_lookup') }}
    )
)

select
    source_row_id,
    json_extract_string(r, '$.indicator.id') as indicator_id,
    json_extract_string(r, '$.indicator.value') as indicator_name,
    json_extract_string(r, '$.country.id') as country_id,
    json_extract_string(r, '$.country.value') as country_name,
    json_extract_string(r, '$.countryiso3code') as countryiso3code,
    json_extract_string(r, '$.date') as date,
    json_extract_string(r, '$.value') as value_raw,
    try_cast(json_extract_string(r, '$.value') as double) as value,
    json_extract_string(r, '$.unit') as unit,
    json_extract_string(r, '$.obs_status') as obs_status,
    json_extract_string(r, '$.decimal') as "decimal"
from records
