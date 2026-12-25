-- Каждая исходная запись попала ровно в один из двух наборов.
select *
from (
    select
        (select count(*) from {{ ref('raw_records') }}) as raw_rows,
        (select count(*) from {{ ref('staging') }}) as staging_rows,
        (select count(*) from {{ ref('quarantine') }}) as quarantine_rows
)
where raw_rows <> staging_rows + quarantine_rows
