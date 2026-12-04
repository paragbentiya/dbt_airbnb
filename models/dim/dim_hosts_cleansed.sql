-- Version 1 of cleansed hosts dimension (view): replaces null host names with 'Anonymous'
{{
    config(
        materialized='view'
    )
}}


with src_hosts as(
    select * from {{ ref('src_hosts') }}
)

select
 host_id,
 nvl(host_name, 'Anonymous') as host_name,
 is_superhost,
 created_at,
 updated_at
from src_hosts