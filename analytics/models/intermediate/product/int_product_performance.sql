-- Intermediate model: Product performance metrics

with order_details as (
    select * from {{ ref('int_order_details') }}
    where is_completed = true  -- Only completed orders
),

product_performance as (
    select
        product_id,
        product_name,
        product_sku,
        category_id,
        category_name,
        parent_category_id,
        is_root_category,
        catalog_price,
        product_cost,
        product_gross_margin,
        product_margin_percent,
        -- Aggregate metrics
        count(distinct order_id) as order_count,
        sum(quantity) as units_sold,
        sum(line_total) as total_revenue,
        sum(item_profit) as total_profit,
        avg(line_total) as avg_line_total,
        avg(quantity) as avg_quantity_per_order,
        -- Safe divide for average profit margin
        safe_divide(sum(item_profit), sum(line_total)) * 100 as realized_margin_percent
    from order_details
    group by
        product_id,
        product_name,
        product_sku,
        category_id,
        category_name,
        parent_category_id,
        is_root_category,
        catalog_price,
        product_cost,
        product_gross_margin,
        product_margin_percent
)

select * from product_performance
