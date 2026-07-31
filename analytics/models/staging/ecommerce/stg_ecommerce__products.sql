-- Staging model for products
-- Includes margin calculations

with source as (
    select * from {{ source('ecommerce_raw', 'products') }}
),

staged as (
    select
        id as product_id,
        name as product_name,
        sku as product_sku,
        category_id,
        cast(price as numeric) as price,
        cast(cost as numeric) as cost,
        -- Calculate gross margin
        cast(price as numeric) - cast(cost as numeric) as gross_margin,
        -- Calculate margin percentage using BigQuery SAFE_DIVIDE
        safe_divide(
            cast(price as numeric) - cast(cost as numeric),
            cast(price as numeric)
        ) * 100 as margin_percent
    from source
)

select * from staged
