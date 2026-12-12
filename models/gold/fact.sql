{% set configs = [
    {
        'table': 'FORMULA.GOLD.OBT',
        'alias': 'gold_obt',
        'columns': ['raceid', 'driverid', 'circuitid', 'constructorid', 'lap', 'position', 'points', 'podium_or_not', 'race_total_ms']
    },
    {
        'table': 'FORMULA.GOLD.DIM_DRIVERS',
        'alias': 'gold_drivers',
        'columns': '',
        'join_condition': 'gold_obt.driverid = gold_drivers.driverid'
    },
    {
        'table': 'FORMULA.GOLD.DIM_RACES',
        'alias': 'gold_races',
        'columns': '',
        'join_condition': 'gold_obt.raceid = gold_races.raceid'
    }
] 
%}

SELECT
    {% for config in configs %}
        {% for col in config.columns %}
            {{ config.alias }}.{{ col }}{% if not (loop.last and loop.parent is none) %},{% endif %}
        {% endfor %}
    {% endfor %}
FROM
    {% for config in configs %}
    {% if loop.first %}
        {{ config.table }} AS {{ config.alias }}
    {% else %}
        LEFT JOIN {{ config.table }} AS {{ config.alias }}
        ON {{ config.join_condition }}
    {% endif %}
    {% endfor %}
