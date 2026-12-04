{# Returns all rows from `model` where `column_name` is strictly greater than 0. #}
{%  macro select_positive_values(model, column_name) %}
Select * from {{model}} where {{column_name}} > 0

{% endmacro %}