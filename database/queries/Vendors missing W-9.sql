SELECT
	vendor_id,
	vendor_name,
	ap_contact_person,
	vendor_phone,
	vendor_email
FROM vendors
WHERE vendor_w9 IS NULL
AND vendor_active = TRUE
ORDER BY vendor_name;
