-- Dimension: Customers
-- Note: Intentionally missing customer_segment (GAP_002) and CLV (GAP_005)
-- Revenue ambiguity exists between total_revenue and order revenue (GAP_006)

with customer_orders as (
    select * from {{ ref('int_customer_orders') }}
),

regions as (
    select * from {{ ref('stg_ecommerce__regions') }}
),

dim_customers as (
    select
        co.customer_id,
        co.customer_name,
        co.customer_email,
        co.created_at,
        co.region_id,
        r.region_name,
        r.implied_continent,
        co.denormalized_revenue as total_revenue,  -- From customer master (GAP_006)
        co.customer_age_days,
        co.tenure_months,
        co.total_order_count,
        co.completed_order_count,
        co.cancelled_order_count,
        co.completed_order_revenue,  -- From orders aggregation (GAP_006)
        co.gross_order_value,
        co.first_order_date,
        co.last_order_date,
        co.avg_order_value,
        co.days_since_last_order,
        co.activity_status
        -- NO customer_segment - this is intentional (GAP_002)
        -- NO customer_lifetime_value - this is intentional (GAP_005)
        -- NO churn_rate - this is intentional (GAP_003)
    from customer_orders co
    left join regions r on co.region_id = r.region_id
)

select * from dim_customers
