-- Singular test: fails if any cleansed listing has minimum_nights < 1
select * from {{ ref('dim_listings_cleansed') }}
where minimum_nights < 1
limit 10