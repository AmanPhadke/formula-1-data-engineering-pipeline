{{
  config(
    materialized = 'incremental',
    )
}}

SELECT * FROM {{ source('staging', 'lap_times') }}


{% if is_incremental() %}
    WHERE _LOADED_AT > (SELECT COALESCE(MAX(_LOADED_AT), '1900-01-01'::TIMESTAMP_NTZ) FROM {{ this }})
{% endif %}


