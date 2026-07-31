-- Staging model for regions
-- Note: Intentionally missing country_id (GAP_004)

with source as (
    select * from {{ source('ecommerce_raw', 'regions') }}
),

staged as (
    select
        id as region_id,
        name as region_name,
        -- Derive implied continent from region name pattern
        case
            when name like '%US' then 'North America'
            when name in ('London', 'Manchester') then 'Europe'
            when name in ('Berlin', 'Munich') then 'Europe'
            when name = 'Paris' then 'Europe'
            when name = 'Tokyo' then 'Asia'
            when name = 'Sydney' then 'Oceania'
            when name = 'Toronto' then 'North America'
            else 'Unknown'
        end as implied_continent
        -- NO country_id column - this is intentional (GAP_004)
    from source
)

select * from staged
