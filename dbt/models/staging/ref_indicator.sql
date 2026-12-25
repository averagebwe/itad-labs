-- Индикаторы, ожидаемые названия и допустимые диапазоны (ЛР № 3).
{{ config(materialized='ephemeral') }}

select *
from (values
    ('SP.DYN.LE00.IN', 'Life expectancy at birth, total (years)', 40, 90),
    ('NY.GDP.PCAP.PP.KD', 'GDP per capita, PPP (constant 2021 international $)', 1000, 200000),
    ('SH.XPD.CHEX.GD.ZS', 'Current health expenditure (% of GDP)', 0, 30)
) as t(indicator_id, expected_name, min_value, max_value)
