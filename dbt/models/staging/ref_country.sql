-- Восемь стран из Project Brief.
{{ config(materialized='ephemeral') }}

select *
from (values
    ('POL', 'PL'), ('CZE', 'CZ'), ('SVK', 'SK'), ('HUN', 'HU'),
    ('ROU', 'RO'), ('BGR', 'BG'), ('LTU', 'LT'), ('DEU', 'DE')
) as t(country_iso3, country_id)
