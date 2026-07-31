-- Dimension: Regions
-- Note: Intentionally missing country relationship (GAP_004)

with regions as (
    select * from {{ ref('stg_ecommerce__regions') }}
),

-- Aggregate regional metrics
regional_metrics as (
    select
        region_id,
        sum(completed_revenue) as total_regional_revenue,
        sum(completed_order_count) as total_regional_orders
    from {{ ref('int_revenue_by_period') }}
    group by region_id
),

dim_regions as (
    select
        r.region_id,
        r.region_name,
        r.implied_continent,
        coalesce(rm.total_regional_revenue, 0) as total_regional_revenue,
        coalesce(rm.total_regional_orders, 0) as total_regional_orders
        -- NO country_id - this is intentional (GAP_004)
        -- NO country_name - this is intentional (GAP_004)
    from regions r
    left join regional_metrics rm on r.region_id = rm.region_id
)

select * from dim_regions
