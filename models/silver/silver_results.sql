{{
  config(
    materialized = 'table',
    unique_key = 'RESULTID'
    )
}}


SELECT
    RESULTID,
    RACEID,
    DRIVERID,
    CONSTRUCTORID,
    {{finish_podium('POSITIONORDER')}} AS PODIUM_OR_NOT,
    POINTS,
    LAPS,
    MILLISECONDS,
    STATUSID,
    _LOADED_AT

FROM {{ ref('bronze_results') }}





