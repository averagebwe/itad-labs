select country_iso3, year, indicator_id
from {{ ref('staging') }}
group by country_iso3, year, indicator_id
having count(*) > 1
