import psycopg2 # connect to PostgreSQL database
import pandas as pd # pandas tools are used for data cleaning and reconciliation

print("Vendor statement reconciliation...") # this line simply provides a heading

connection = psycopg2.connect(
	host="localhost",
	database="TV_DB_1",
	user="postgres",
	password="Lun@R33d525!",
	port="5432")
# source: 'Python Programming and SQL' by Alan P. Cochran, published in 2024
# psycopg2 is a library that allows connection to a PostgreSQL database and SQL execution
# had to list the database information to establish the connection

cursor = connection.cursor()
# a cursor is needed to execute SQL and fetch results from the database

cursor.execute("""
SELECT
	ap_inv_id AS invoice_number,
	ap_inv_date AS invoice_date,
	ap_inv_amt AS invoice_amount
FROM ap_invoices
WHERE vendor_id = 107
AND ap_inv_date >= '2026-05-01'
AND ap_inv_date < '2026-06-01';
""")
# this retrieves database invoices to compare against the vendor statement

db_invoices = pd.DataFrame(cursor.fetchall(),
	                       columns=["invoice_number", "invoice_date", "invoice_amount"])

statement = pd.read_csv(r"C:\CAPSTONE1\vendor107_may2026_parser.csv")
# these 2 lines fetch the data from its source and load it into a pandas DataFrame
# the 'db_invoices' line should remain unchanged
# the 'statement' line will need updated each time to upload the correct statment
# incase the whole line is accidentally erased in editing, line 34 should look like this:
# statement = pd.read_csv("vendor046_may2021.csv") 
# and only the file name replaced

statement.columns = [
    "invoice_number",
    "invoice_date",
    "due_date",
    "invoice_amount",
    "notes"]

# standardize invoice numbers to ensure consistent matching during reconciliation
# convert to string type and strip trailing spaces from both sets 
db_invoices["invoice_number"] = db_invoices["invoice_number"].astype(str).str.strip()
statement["invoice_number"] = statement["invoice_number"].astype(str).str.strip()

# standaridize dates to the datetime format and ONLY the date (stripping the time component)
db_invoices["invoice_date"] = pd.to_datetime(db_invoices["invoice_date"]).dt.date
statement["invoice_date"] = pd.to_datetime(statement["invoice_date"]).dt.date

# standardize invoice numbers
db_invoices["invoice_amount"] = (
	db_invoices["invoice_amount"]
	.astype(str)
	.str.replace(r"[^0-9.-]", "", regex = True) # removes '$' and ','', keeps numbers, '.' & '-'
	.astype(float)
	.round(2))

statement["invoice_amount"] = (
	statement["invoice_amount"]
	.astype(str)
	.str.replace(r"[^0-9.-]", "", regex = True) # removes '$' and ','', keeps '.' & '-' & '0-9'
	.astype(float)
	.round(2))

criteria = ["invoice_number", "invoice_date", "invoice_amount"]
# these are the fields that must match  to be considered the same invoice from both sources

matched = statement.merge(db_invoices, on = criteria, how = "inner")
# this performs an inner merge to find all matches based on the criteria

statement_only = statement.merge(db_invoices, on = criteria, how="left", indicator = True)
statement_only = statement_only[statement_only["_merge"] == "left_only"].drop(columns = "_merge")
# find invoices that only on the statement & missing from the database

database_only = db_invoices.merge(statement, on = criteria, how = "left", indicator = True)
database_only = database_only[database_only["_merge"] == "left_only"].drop(columns = "_merge")
# find invoices that are only in the database & missing from the statement

print("\nMATCHED:")
print(matched)

print("\nON STATEMENT BUT NOT IN DB:")
print(statement_only)

print("\nIN DB BUT NOT ON STATEMENT:")
print(database_only)

with pd.ExcelWriter(r"C:\CAPSTONE1\RECONS\VENDOR107RECON.xlsx") as writer:
	matched.to_excel(writer, sheet_name="MATCHED", index = False)
	statement_only.to_excel(writer, sheet_name="ST_ONLY", index = False)
	database_only.to_excel(writer, sheet_name="DB_ONLY", index = False)
# create excel reconciliation report

cursor.close()
connection.close()
# close the database connection

print("\nReconciliation complete.")
# confirmation that the reconciliation has finished

