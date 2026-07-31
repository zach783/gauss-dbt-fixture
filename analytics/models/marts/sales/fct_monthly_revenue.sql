-- Fact: Monthly Revenue
-- Note: Intentionally missing fiscal_quarter aggregation (GAP_001)

with revenue_by_period as (
    select * from {{ ref('int_revenue_by_period') }}
),

with_mom as (
    select
        order_year,
        order_month,
        region_id,
        region_name,
        implied_continent,
        completed_order_count,
        cancelled_order_count,
        pending_order_count,
        total_order_count,
        completed_revenue,
        gross_revenue,
        -- Month-over-month calculations using LAG
        lag(completed_revenue) over (
            partition by region_id
            order by order_year, order_month
        ) as prev_month_revenue,
        completed_revenue - coalesce(
            lag(completed_revenue) over (
                partition by region_id
                order by order_year, order_month
            ), 0
        ) as mom_revenue_change,
        safe_divide(
            completed_revenue - coalesce(
                lag(completed_revenue) over (
                    partition by region_id
                    order by order_year, order_month
                ), 0
            ),
            nullif(
                lag(completed_revenue) over (
                    partition by region_id
                    order by order_year, order_month
                ), 0
            )
        ) * 100 as mom_revenue_change_percent
        -- NO fiscal_quarter aggregation - this is intentional (GAP_001)
    from revenue_by_period
),

fct_monthly_revenue as (
    select
        order_year,
        order_month,
        -- Create a sortable period key
        order_year * 100 + order_month as period_key,
        region_id,
        region_name,
        implied_continent,
        completed_order_count,
        cancelled_order_count,
        pending_order_count,
        total_order_count,
        completed_revenue,
        gross_revenue,
        prev_month_revenue,
        mom_revenue_change,
        mom_revenue_change_percent,
        -- Profit margin (assuming 30% average margin since we don't have item-level data here)
        completed_revenue * 0.30 as estimated_profit
        -- NO fiscal_quarter - this is intentional (GAP_001)
        -- NO quarterly_revenue aggregation - this is intentional (GAP_001)
    from with_mom
)

select * from fct_monthly_revenue
