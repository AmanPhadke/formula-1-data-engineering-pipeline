{{
  config(
    materialized = 'ephemeral',
    )
}}



WITH ep_drivers AS
(
    SELECT
        DRIVERID, 
        FORENAME, 
        SURNAME, 
        NATIONALITY, 
        DOB, 
        DRIVER_AGE AS CURRENT_AGE

    FROM 
        {{ ref('silver_drivers') }}
)

SELECT * FROM ep_drivers