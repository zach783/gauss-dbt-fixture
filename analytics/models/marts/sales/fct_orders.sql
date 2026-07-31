-- Fact: Orders
-- Note: Intentionally missing fiscal_quarter (GAP_001)

with order_details as (
    select * from {{ ref('int_order_details') }}
),

customers as (
    select * from {{ ref('dim_customers') }}
),

regions as (
    select * from {{ ref('dim_regions') }}
),

order_aggregates as (
    select
        order_id,
        customer_id,
        order_date,
        order_total,
        order_status,
        region_id,
        order_year,
        order_month,
        is_completed,
        is_cancelled,
        is_pending,
        sum(item_profit) as order_profit,
        sum(line_total) as order_item_total,
        count(order_item_id) as item_count
    from order_details
    group by
        order_id,
        customer_id,
        order_date,
        order_total,
        order_status,
        region_id,
        order_year,
        order_month,
        is_completed,
        is_cancelled,
        is_pending
),

fct_orders as (
    select
        oa.order_id,
        oa.customer_id,
        c.customer_name,
        c.customer_email,
        oa.order_date,
        oa.order_year,
        oa.order_month,
        oa.order_total,
        oa.order_status,
        oa.region_id,
        r.region_name,
        r.implied_continent,
        oa.is_completed,
        oa.is_cancelled,
        oa.is_pending,
        oa.order_profit,
        oa.order_item_total,
        oa.item_count,
        -- Profit margin
        safe_divide(oa.order_profit, oa.order_item_total) * 100 as profit_margin_percent
        -- NO fiscal_quarter - this is intentional (GAP_001)
    from order_aggregates oa
    left join customers c on oa.customer_id = c.customer_id
    left join regions r on oa.region_id = r.region_id
)

select * from fct_orders
