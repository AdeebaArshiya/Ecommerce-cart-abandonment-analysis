-- =========================================================================
-- QUERY 3: Cart Abandonment & Lost Revenue by Price Tier
-- Purpose: Identify whether higher-priced items abandon at higher rates
--          and pinpoint which price bracket holds the most recoverable revenue
-- =========================================================================

WITH item_funnel AS (
    SELECT
        user_session,
        product_id,
        MAX(price) AS item_price,
        CASE
            WHEN MAX(price) < 5 THEN '1. Budget (<$5)'
            WHEN MAX(price) < 15 THEN '2. Mid-Range ($5-$15)'
            WHEN MAX(price) < 50 THEN '3. Premium ($15-$50)'
            ELSE '4. Luxury ($50+)'
        END AS price_tier,
        MAX(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS was_carted,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS was_purchased
    FROM events
    WHERE event_type IN ('cart', 'purchase')
    GROUP BY user_session, product_id
)
SELECT
    price_tier,
    SUM(was_carted) AS carted_items,
    SUM(CASE WHEN was_carted = 1 AND was_purchased = 1 THEN 1 ELSE 0 END) AS purchased_items,
    ROUND(
        (SUM(was_carted) - SUM(CASE WHEN was_carted = 1 AND was_purchased = 1 THEN 1 ELSE 0 END)) * 100.0
        / NULLIF(SUM(was_carted), 0),
        2
    ) AS abandonment_rate_pct,
    ROUND(SUM(CASE WHEN was_carted = 1 AND was_purchased = 0 THEN item_price ELSE 0 END), 2) AS abandoned_revenue_usd
FROM item_funnel
GROUP BY price_tier
ORDER BY price_tier;