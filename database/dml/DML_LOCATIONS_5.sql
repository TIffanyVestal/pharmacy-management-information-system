BEGIN;

UPDATE locations
SET loc_zip = CASE
	WHEN loc_city = 'Warren' THEN '44483'
	WHEN loc_city = 'Liberty' THEN '44505'
	WHEN loc_city = 'Hubbard' THEN '44425'
	WHEN loc_city = 'Brookfield' THEN '44403'
	ELSE loc_zip
END;

COMMIT;