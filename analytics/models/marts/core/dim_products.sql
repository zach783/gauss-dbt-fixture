-- Dimension: Products
-- Includes category hierarchy path

with products as (
    select * from {{ ref('stg_ecommerce__products') }}
),

categories as (
    select * from {{ ref('stg_ecommerce__categories') }}
),

-- Build category hierarchy (2 levels max for simplicity)
category_hierarchy as (
    select
        c.category_id,
        c.category_name,
        c.parent_category_id,
        c.is_root_category,
        coalesce(parent.category_name, c.category_name) as root_category_name,
        case
            when c.is_root_category then c.category_name
            else concat(coalesce(parent.category_name, ''), ' > ', c.category_name)
        end as category_path
    from categories c
    left join categories parent on c.parent_category_id = parent.category_id
),

product_performance as (
    select * from {{ ref('int_product_performance') }}
),

dim_products as (
    select
        p.product_id,
        p.product_name,
        p.product_sku,
        p.category_id,
        ch.category_name,
        ch.root_category_name,
        ch.category_path,
        ch.is_root_category as is_root_category_product,
        p.price,
        p.cost,
        p.gross_margin,
        p.margin_percent,
        -- Performance metrics
        coalesce(pp.order_count, 0) as order_count,
        coalesce(pp.units_sold, 0) as units_sold,
        coalesce(pp.total_revenue, 0) as total_revenue,
        coalesce(pp.total_profit, 0) as total_profit,
        pp.realized_margin_percent
    from products p
    left join category_hierarchy ch on p.category_id = ch.category_id
    left join product_performance pp on p.product_id = pp.product_id
)

select * from dim_products
