{{
  config(
    materialized = 'ephemeral',
    )
}}



WITH ep_races AS
(
    SELECT
        RACEID, 
        CIRCUITID, 
        RACE_NAME, 
        DATE AS RACE_DATE, 
        YEAR AS RACE_YEAR

    FROM 
        {{ ref('silver_races') }}
)

SELECT * FROM ep_races