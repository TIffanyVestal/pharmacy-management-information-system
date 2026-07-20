--A payment was recorded as cash but was actually a check
--payment type is updated to 'check' and the check number is recorded
BEGIN;

UPDATE ar_payments
SET ar_pmt_type = 'check'
WHERE ar_pmt_id = 4;

UPDATE ar_payments
SET ar_check_num = '2207'
WHERE ar_pmt_id = 4;

COMMIT;