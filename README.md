# Budget & Pantry

## Run locally

Create a virtual environment, activate it, and install dependencies with `python -m pip install -r requirements.txt`. For a fresh install, run `python database.py` once to create and seed `pantry.db`.

For an existing Stage 2 database, run `sqlite3 -bail pantry.db < stage3_indexes.sql` from the project directory to add the report indexes in one transaction. You can rerun the migration safely. Start the app with `python -m uvicorn main:app` and open http://127.0.0.1:8000.

## Stage 3 demo notes

### SQL parameter binding

In [database.py](database.py), show `save_item()` binding item fields and `report()` binding the filter values with `?` placeholders. The report assembles its WHERE clause from fixed SQL fragments and passes user values separately. Add an item named `Chef's oats` to demonstrate that an apostrophe is stored as part of the name. [Python sqlite3 documentation](https://docs.python.org/3/library/sqlite3.html#how-to-use-placeholders-to-bind-values-in-sql-queries)

### Report indexes

| Index | Query it supports |
| --- | --- |
| `pantry_category_price (category_id, unit_price_cents)` | The filtered list and aggregate queries on `/reports` when a category is selected, with or without a unit-price range. SQLite can find a category first and then search its price range. |
| `pantry_price (unit_price_cents)` | The same report queries when a price range is supplied across all categories. SQLite can search by price directly. |

Run these statements in `sqlite3 -readonly pantry.db` to show the report list plans. Look for `SEARCH p USING INDEX` with the corresponding index name. The report still sorts matches by item name and ID, which can require a temporary B-tree. The primary keys support item lookups and category joins, and the unique constraint on category names provides an index for the category dropdown's alphabetical order. [SQLite query planning](https://www.sqlite.org/queryplanner.html) · [EXPLAIN QUERY PLAN](https://www.sqlite.org/eqp.html)

```sql
EXPLAIN QUERY PLAN
SELECT p.*, c.name AS category_name
FROM pantry_items AS p JOIN categories AS c ON c.id = p.category_id
WHERE p.category_id = 1 AND p.unit_price_cents >= 100 AND p.unit_price_cents <= 200
ORDER BY p.name, p.id;

EXPLAIN QUERY PLAN
SELECT p.*, c.name AS category_name
FROM pantry_items AS p JOIN categories AS c ON c.id = p.category_id
WHERE p.unit_price_cents >= 100 AND p.unit_price_cents <= 200
ORDER BY p.name, p.id;
```

### Transactions and isolation

`report()` starts a deferred transaction with `BEGIN`. Its first SELECT establishes the read snapshot, and the second SELECT calculates the count, total, and average from that same snapshot. The connection context commits on success and rolls back on an exception. The application uses separate connections and SQLite's default serializable isolation. In the database's rollback-journal mode, SQLite permits one writer at a time, and an active report reader can delay a write commit. A fresh report can see an inventory change after the write commits. [SQLite isolation](https://www.sqlite.org/isolation.html) · [SQLite transactions](https://www.sqlite.org/lang_transaction.html)


# AI Usage

I used OpenAI Codex to help set up FastAPI, assist in writing HTML templates, review the database code, clean up SQL queries, and debug implementation errors. Codex also helped me in adding indexes for the Stage 3 report filters. To verify the output, I tested the affected features after making each change and made appropriate edits to the generated code to better fit the project.