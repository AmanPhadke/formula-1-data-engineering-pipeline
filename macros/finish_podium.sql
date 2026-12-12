{% macro finish_podium(position_col) %}
    CASE
        WHEN {{ position_col }} = 1 THEN 1  
        WHEN {{ position_col }} BETWEEN 2 AND 3 THEN 2  
        WHEN {{ position_col }} BETWEEN 4 AND 10 THEN 3 
        ELSE 4                                           
    END
  
{% endmacro %}