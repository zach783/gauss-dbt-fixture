-- Staging model for categories
-- Hierarchical product categories with parent relationships

with source as (
    select * from {{ source('ecommerce_raw', 'categories') }}
),

staged as (
    select
        id as category_id,
        name as category_name,
        parent_id as parent_category_id,
        description as category_description,
        -- Flag for root categories (no parent)
        case
            when parent_id is null then true
            else false
        end as is_root_category
    from source
)

select * from staged
