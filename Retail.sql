CREATE TABLE transaction_cleaned AS
SELECT 
    UserId,
    TransactionId,
    TransactionTime,
    ItemCode,
    TRIM(ItemDescription) AS ItemDescription,
    NumberOfItemsPurchased,
    CostPerItem,
    Country
FROM transaction_data;

ALTER TABLE transaction_cleaned
ADD COLUMN txn_time TIMESTAMP;

UPDATE transaction_cleaned
SET txn_time = to_timestamp(TransactionTime, 'Dy Mon DD HH24:MI:SS TZ YYYY');

CREATE TABLE retail_clean AS
SELECT DISTINCT
    UserId,
    TransactionId,
    txn_time,
    CAST(txn_time AS date) AS TransactionDate,
    ItemCode,
    INITCAP(ItemDescription) AS ItemDescription,
    NumberOfItemsPurchased,
    CostPerItem,
    (NumberOfItemsPurchased * CostPerItem) AS Revenue,
    Country
FROM transaction_cleaned
WHERE UserId > 0
  AND NumberOfItemsPurchased > 0
  AND CostPerItem > 0
  AND txn_time IS NOT NULL
  AND ItemCode IS NOT NULL;

  SELECT COUNT(*) FROM retail_clean;

  CREATE OR REPLACE VIEW v_retail_final AS
SELECT
    UserId,
    TransactionId,
    txn_time AS TransactionTimestamp,
    TransactionDate,
    ItemCode,
    ItemDescription,
    NumberOfItemsPurchased,
    CostPerItem,
    Revenue,
    Country
FROM retail_clean;

SELECT * FROM retail_clean LIMIT 10;