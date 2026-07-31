-- Fact: Order Items
-- Line item level fact for product analysis

with order_details as (
    select * from {{ ref('int_order_details') }}
),

products as (
    select * from {{ ref('dim_products') }}
),

fct_order_items as (
    select
        od.order_item_id,
        od.order_id,
        od.customer_id,
        od.order_date,
        od.order_year,
        od.order_month,
        od.order_status,
        od.region_id,
        od.is_completed,
        od.product_id,
        p.product_name,
        p.product_sku,
        p.category_id,
        p.category_name,
        p.category_path,
        od.quantity,
        od.unit_price,
        od.line_total,
        od.product_cost,
        od.item_profit,
        -- Margin on this item
        safe_divide(od.item_profit, od.line_total) * 100 as item_margin_percent
    from order_details od
    left join products p on od.product_id = p.product_id
)

select * from fct_order_items
