{{
  config(
    materialized = 'incremental',
    unique_key = 'RACEID'
    )
}}


SELECT
    RACEID,
    YEAR,
    ROUND,
    CIRCUITID,
    REPLACE(NAME, ' ', '_') AS RACE_NAME,
    DATE,
    _LOADED_AT

FROM {{ ref('bronze_races') }}
