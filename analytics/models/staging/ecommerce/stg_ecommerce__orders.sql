-- Staging model for orders
-- Note: Intentionally missing fiscal_quarter (GAP_001)

with source as (
    select * from {{ source('ecommerce_raw', 'orders') }}
),

staged as (
    select
        id as order_id,
        customer_id,
        cast(order_date as date) as order_date,
        cast(total_amount as numeric) as total_amount,
        status as order_status,
        region_id,
        -- Extract year and month using BigQuery EXTRACT
        extract(year from cast(order_date as date)) as order_year,
        extract(month from cast(order_date as date)) as order_month,
        -- Status flags
        case when status = 'completed' then true else false end as is_completed,
        case when status = 'cancelled' then true else false end as is_cancelled,
        case when status = 'pending' then true else false end as is_pending
        -- NO fiscal_quarter column - this is intentional (GAP_001)
    from source
)

select * from staged
