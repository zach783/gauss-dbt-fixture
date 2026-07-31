-- Staging model for customers
-- Note: Intentionally missing customer_segment (GAP_002) and CLV (GAP_005)

with source as (
    select * from {{ source('ecommerce_raw', 'customers') }}
),

staged as (
    select
        id as customer_id,
        name as customer_name,
        email as customer_email,
        cast(created_at as date) as created_at,
        region_id,
        cast(total_revenue as numeric) as total_revenue,
        -- Calculate customer age in days using BigQuery DATE_DIFF
        date_diff(current_date(), cast(created_at as date), day) as customer_age_days,
        -- Calculate tenure in months
        date_diff(current_date(), cast(created_at as date), month) as tenure_months,
        -- Customer activity classification based on recency
        case
            when date_diff(current_date(), cast(created_at as date), day) <= 90 then 'new'
            when date_diff(current_date(), cast(created_at as date), day) <= 365 then 'active'
            else 'dormant'
        end as customer_activity_status
        -- NO customer_segment column - this is intentional (GAP_002)
        -- NO customer_lifetime_value - this is intentional (GAP_005)
    from source
)

select * from staged
