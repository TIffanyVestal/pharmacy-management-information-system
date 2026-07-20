# this script mimics the Vendor Statement Recon Script
import psycopg2
import pandas as pd

print("POS inventory count reconciliation...")

conn = psycopg2.connect(
	host="localhost",
	database="TV_DB_1",
	user="postgres",
	password="Lun@R33d525!",
	port="5432")

cursor = conn.cursor()

cursor.execute("""
WITH latest_counts AS (
	SELECT
		stock_tracker.item_id,
		stock_tracker.loc_id,
		stock_tracker.count_date,
		stock_tracker.phys_count,
		ROW_NUMBER() OVER (
			PARTITION BY stock_tracker.item_id, stock_tracker.loc_id
			ORDER BY stock_tracker.count_date DESC
		) AS rn
	FROM stock_tracker)

SELECT
	items.item_sku,
	items.item_name,
	latest_counts.loc_id,
	latest_counts.phys_count AS db_value
FROM latest_counts
JOIN items
	ON items.item_id = latest_counts.item_id
WHERE latest_counts.rn = 1;
""")

db_counts = pd.DataFrame(cursor.fetchall(),
						 columns=["item_sku", "item_name", "loc_id", "DB_VALUE"])

pos_export = pd.read_csv("C:\CAPSTONE1\pos_inventory_export.csv")

db_counts["item_sku"] = db_counts["item_sku"].astype(str).str.strip()
pos_export["item_sku"] = pos_export["item_sku"].astype(str).str.strip()

db_counts["loc_id"] = db_counts["loc_id"].fillna(0).astype(int)
pos_export["loc_id"] = pos_export["loc_id"].fillna(0).astype(int)

db_counts["DB_VALUE"] = db_counts["DB_VALUE"].fillna(0).astype(int)
pos_export["POS_VALUE"] = pos_export["pos_value"].fillna(0).astype(int)

criteria = ["item_sku", "loc_id"]

reconciliation = pos_export.merge(db_counts, on=criteria, how = "left")

reconciliation["item_name"] = reconciliation["item_name_y"].combine_first(reconciliation["item_name_x"])
reconciliation["matched"] = reconciliation["DB_VALUE"] == reconciliation["POS_VALUE"]

reconciliation = reconciliation[[
	"item_sku",
	"item_name",
	"loc_id",
	"DB_VALUE",
	"POS_VALUE",
	"matched"]]

reconciliation = reconciliation.sort_values(
	by=["matched", "item_name"],
	ascending=[True, True])

print("\nPOS INVENTORY RECONCILIATION:")
print(reconciliation)

with pd.ExcelWriter(r"C:\CAPSTONE1\RECONS\POS_INVENTORY_RECON.xlsx") as writer:
	reconciliation.to_excel(writer, sheet_name = "RECONCILIATION", index = False)

cursor.close()
conn.close()

print("\nReconciliation complete.")
