-- Intermediate model: Customer order aggregates
-- Note: Intentionally missing churn_rate (GAP_003) and CLV (GAP_005)

with customers as (
    select * from {{ ref('stg_ecommerce__customers') }}
),

orders as (
    select * from {{ ref('stg_ecommerce__orders') }}
),

customer_order_stats as (
    select
        customer_id,
        count(*) as total_order_count,
        count(case when is_completed then 1 end) as completed_order_count,
        count(case when is_cancelled then 1 end) as cancelled_order_count,
        sum(case when is_completed then total_amount else 0 end) as completed_order_revenue,
        sum(total_amount) as gross_order_value,
        min(order_date) as first_order_date,
        max(order_date) as last_order_date,
        avg(case when is_completed then total_amount end) as avg_order_value
    from orders
    group by customer_id
),

customer_orders as (
    select
        c.customer_id,
        c.customer_name,
        c.customer_email,
        c.created_at,
        c.region_id,
        c.total_revenue as denormalized_revenue,  -- From customer master (GAP_006)
        c.customer_age_days,
        c.tenure_months,
        coalesce(cos.total_order_count, 0) as total_order_count,
        coalesce(cos.completed_order_count, 0) as completed_order_count,
        coalesce(cos.cancelled_order_count, 0) as cancelled_order_count,
        coalesce(cos.completed_order_revenue, 0) as completed_order_revenue,  -- From orders (GAP_006)
        coalesce(cos.gross_order_value, 0) as gross_order_value,
        cos.first_order_date,
        cos.last_order_date,
        cos.avg_order_value,
        -- Days since last order
        date_diff(current_date(), cos.last_order_date, day) as days_since_last_order,
        -- Basic activity status (not churn rate - GAP_003)
        case
            when cos.last_order_date is null then 'never_ordered'
            when date_diff(current_date(), cos.last_order_date, day) <= 30 then 'active'
            when date_diff(current_date(), cos.last_order_date, day) <= 90 then 'at_risk'
            else 'dormant'
        end as activity_status
        -- NO churn_rate - this is intentional (GAP_003)
        -- NO customer_lifetime_value projection - this is intentional (GAP_005)
    from customers c
    left join customer_order_stats cos on c.customer_id = cos.customer_id
)

select * from customer_orders
