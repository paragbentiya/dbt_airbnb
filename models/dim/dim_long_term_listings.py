"""Snowpark Python model filtering cleansed Airbnb listings to long-term stays (>= 30 nights)."""


def model(dbt, session):
    """Return cleansed listings with minimum_nights >= 30."""
    dbt.config(materialized="table")
    listings_df = dbt.ref("dim_listings_cleansed")
    return listings_df.filter(listings_df["minimum_nights"] >= 30)
