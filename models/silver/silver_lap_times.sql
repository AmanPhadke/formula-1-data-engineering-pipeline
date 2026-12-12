{{
  config(
    materialized = 'incremental',
    unique_key = ['RACEID', 'DRIVERID', 'LAP']
    )
}}

SELECT *
FROM {{ ref('bronze_lap_times') }}

