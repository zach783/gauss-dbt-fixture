-- Intermediate model: Revenue by period
-- Note: Intentionally missing fiscal_quarter aggregation (GAP_001)

with orders as (
    select * from {{ ref('stg_ecommerce__orders') }}
),

regions as (
    select * from {{ ref('stg_ecommerce__regions') }}
),

revenue_by_period as (
    select
        o.order_year,
        o.order_month,
        o.region_id,
        r.region_name,
        r.implied_continent,
        -- Only include completed orders in revenue
        count(case when o.is_completed then 1 end) as completed_order_count,
        count(case when o.is_cancelled then 1 end) as cancelled_order_count,
        count(case when o.is_pending then 1 end) as pending_order_count,
        count(*) as total_order_count,
        sum(case when o.is_completed then o.total_amount else 0 end) as completed_revenue,
        sum(o.total_amount) as gross_revenue
        -- NO fiscal_quarter aggregation - this is intentional (GAP_001)
    from orders o
    left join regions r on o.region_id = r.region_id
    group by
        o.order_year,
        o.order_month,
        o.region_id,
        r.region_name,
        r.implied_continent
)

select * from revenue_by_period
