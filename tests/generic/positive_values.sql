{# Generic test: fails if any row in `model` has `column_name` <= 0. #}
{% test positive_values(model, column_name) %}
select * from {{model}} where {{column_name}} <= 0
{% endtest %}