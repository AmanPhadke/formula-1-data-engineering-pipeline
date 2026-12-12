{% macro driver_age(dob) %}

    datediff('year', dob, current_date())
    - iff(
            month(current_date()) < month({{ dob }})
            or (month(current_date()) = month({{ dob }}) and day(current_date()) < day({{ dob }})),
            1, 0
        )

{% endmacro %}