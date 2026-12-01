-- =========================================================================
-- QUERY 2: Post-Cart Next-Action Tracking (Window Function: LEAD)
-- Purpose: Identify what shoppers do immediately after adding an item to cart
-- =========================================================================

WITH event_sequence AS (
    SELECT
        user_session,
        event_time,
        event_type,
        -- Look ahead to the very next action within the same shopping session
        LEAD(event_type) OVER (
            PARTITION BY user_session
            ORDER BY event_time
        ) AS next_event
    FROM events
)
SELECT
    COALESCE(next_event, 'session_exit') AS next_action_after_cart,
    COUNT(*) AS event_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_cart_events
FROM event_sequence
WHERE event_type = 'cart'
GROUP BY COALESCE(next_event, 'session_exit')
ORDER BY event_count DESC;