select *
from {{ ref('fct_orders') }}
where 1=1
    and item_discount_amount < 0