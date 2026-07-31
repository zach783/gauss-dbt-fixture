-- Intermediate model: Enriched order details
-- Joins orders with items, products, and categories

with orders as (
    select * from {{ ref('stg_ecommerce__orders') }}
),

order_items as (
    select * from {{ ref('stg_ecommerce__order_items') }}
),

products as (
    select * from {{ ref('stg_ecommerce__products') }}
),

categories as (
    select * from {{ ref('stg_ecommerce__categories') }}
),

enriched_items as (
    select
        oi.order_item_id,
        oi.order_id,
        oi.product_id,
        oi.quantity,
        oi.unit_price,
        oi.line_total,
        p.product_name,
        p.product_sku,
        p.price as catalog_price,
        p.cost as product_cost,
        p.gross_margin as product_gross_margin,
        p.margin_percent as product_margin_percent,
        c.category_id,
        c.category_name,
        c.parent_category_id,
        c.is_root_category
    from order_items oi
    left join products p on oi.product_id = p.product_id
    left join categories c on p.category_id = c.category_id
),

order_details as (
    select
        o.order_id,
        o.customer_id,
        o.order_date,
        o.total_amount as order_total,
        o.order_status,
        o.region_id,
        o.order_year,
        o.order_month,
        o.is_completed,
        o.is_cancelled,
        o.is_pending,
        ei.order_item_id,
        ei.product_id,
        ei.quantity,
        ei.unit_price,
        ei.line_total,
        ei.product_name,
        ei.product_sku,
        ei.catalog_price,
        ei.product_cost,
        ei.product_gross_margin,
        ei.product_margin_percent,
        ei.category_id,
        ei.category_name,
        ei.parent_category_id,
        ei.is_root_category,
        -- Calculate item-level profit
        ei.line_total - (ei.product_cost * ei.quantity) as item_profit
    from orders o
    left join enriched_items ei on o.order_id = ei.order_id
)

select * from order_details
