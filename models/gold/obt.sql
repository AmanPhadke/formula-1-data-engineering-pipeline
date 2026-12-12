{% set configs = [
    {
        'table': 'FORMULA.SILVER.SILVER_LAP_TIMES',
        'alias': 'silver_lap_times',
        'columns': ['raceid', 'driverid', 'lap', 'position', 'milliseconds as lap_ms']
    },
    {
        'table': 'FORMULA.SILVER.SILVER_DRIVERS',
        'alias': 'silver_drivers',
        'columns': ['forename', 'surname', 'nationality', 'dob', 'driver_age'],
        'join_condition': 'silver_lap_times.driverid = silver_drivers.driverid'
    },
    {
        'table': 'FORMULA.SILVER.SILVER_RACES',
        'alias': 'silver_races',
        'columns': ['year', 'round', 'race_name', 'date as race_date', 'circuitid'],
        'join_condition': 'silver_lap_times.raceid = silver_races.raceid'
    },
    {
        'table': 'FORMULA.SILVER.SILVER_RESULTS',
        'alias': 'silver_results',
        'columns': ['constructorid', 'points', 'podium_or_not', 'milliseconds as race_total_ms'],
        'join_condition': 'silver_lap_times.raceid = silver_results.raceid AND silver_lap_times.driverid = silver_results.driverid'
    }
] %}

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