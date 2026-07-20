BEGIN;
--Before writing my DML statements, I need to create a few columns
ALTER TABLE locations
 ADD COLUMN loc_city VARCHAR(100),
 ADD COLUMN loc_state CHAR(2),
 ADD COLUMN loc_zip VARCHAR(10);
--DML BELOW: splitting city and state into their own column by delimeter
--Then splitting 'state' away from 'city' by delimeter
--AND making sure the 2 letters in 'loc_state' are uppsercase
UPDATE locations
SET loc_city = TRIM(SPLIT_PART(loc_name, '-', 2));

UPDATE locations
SET loc_name = TRIM(SPLIT_PART(loc_name, '-', 1));

UPDATE locations
SET loc_state = UPPER(TRIM(SPLIT_PART(loc_city, ',', 2)));

UPDATE locations
SET loc_city = TRIM(SPLIT_PART(loc_city, ',', 1));

COMMIT;


COMMIT;