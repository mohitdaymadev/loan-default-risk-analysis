SELECT COUNT(*) AS loans, COUNT(DISTINCT loan_id) AS unique_loans, COUNT(DISTINCT account_id) AS accounts FROM loan;
SELECT status, COUNT(*) AS loans FROM loan GROUP BY status ORDER BY status;
SELECT COUNT(*) AS transactions, MIN(date) AS first_date, MAX(date) AS last_date FROM trans;
SELECT COUNT(*) AS loans_without_owner FROM loan l
LEFT JOIN disposition d ON d.account_id = l.account_id AND d.type = 'OWNER' WHERE d.client_id IS NULL;
