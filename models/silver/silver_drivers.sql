{{
  config(
    materialized = 'incremental',
    unique_key = 'DRIVERID'
    )
}}

SELECT 
    DRIVERID,
    {{trim_upper('DRIVERREF')}} AS DRIVER_REF,
    FORENAME,
    SURNAME,
    DOB,
    NATIONALITY,
    {{driver_age('dob')}} AS DRIVER_AGE,
    _LOADED_AT

FROM {{ ref('bronze_drivers') }}