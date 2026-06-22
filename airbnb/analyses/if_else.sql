
{%- set flag = 2 -%}

SELECT * FROM {{ ref("bronze_bookings") }}
{# WHERE NIGHTS_BOOKED > {{ nights_booked }} #}

{% if flag == 1 %}
    WHERE NIGHTS_BOOKED > 1
{%  else%}
    WHERE NIGHTS_BOOKED < 1
{% endif %}
    