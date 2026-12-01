-- =========================================================================
-- QUERY 1: Session-Level Conversion Funnel & Abandoned Cart Revenue
-- Purpose: Quantify overall funnel drop-off and total revenue left in carts
-- =========================================================================

WITH session_summary AS (
    SELECT
        user_session,
        -- Flag whether each session reached each funnel stage (1 = Yes, 0 = No)
        MAX(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS has_view,
        MAX(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS has_cart,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS has_purchase,
        -- Calculate dollar value carted vs. purchased per session
        SUM(CASE WHEN event_type = 'cart' THEN price ELSE 0 END) AS cart_value,
        SUM(CASE WHEN event_type = 'purchase' THEN price ELSE 0 END) AS purchase_value
    FROM events
    GROUP BY user_session
)
SELECT
    COUNT(*) AS total_sessions,
    SUM(has_view) AS view_sessions,
    SUM(has_cart) AS cart_sessions,
    SUM(has_purchase) AS purchase_sessions,
    ROUND(SUM(has_cart) * 100.0 / NULLIF(SUM(has_view), 0), 2) AS view_to_cart_pct,
    ROUND(SUM(has_purchase) * 100.0 / NULLIF(SUM(has_cart), 0), 2) AS cart_to_purchase_pct,
    ROUND((SUM(has_cart) - SUM(has_purchase)) * 100.0 / NULLIF(SUM(has_cart), 0), 2) AS cart_abandonment_pct,
    ROUND(SUM(purchase_value), 2) AS total_revenue_usd,
    ROUND(SUM(CASE WHEN has_cart = 1 AND has_purchase = 0 THEN cart_value ELSE 0 END), 2) AS abandoned_cart_value_usd
FROM session_summary;