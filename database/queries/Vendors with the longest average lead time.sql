SELECT
	vendors.vendor_name,
	avg_lead_time.avg_lead_time
FROM avg_lead_time
JOIN vendors ON vendors.vendor_id = avg_lead_time.vendor_id
ORDER BY avg_lead_time.avg_lead_time DESC
LIMIT 10;
