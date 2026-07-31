-- Staging model for order items
-- Basic type casting only

with source as (
    select * from {{ source('ecommerce_raw', 'order_items') }}
),

staged as (
    select
        id as order_item_id,
        order_id,
        product_id,
        cast(quantity as int64) as quantity,
        cast(unit_price as numeric) as unit_price,
        cast(line_total as numeric) as line_total
    from source
)

select * from staged
