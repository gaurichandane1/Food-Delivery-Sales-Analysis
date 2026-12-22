# Food Delivery Sales Analysis

A menu-driven command-line application that analyzes food delivery orders using **Python** and **SQL (SQLite)**. No `pip install` is needed, because `sqlite3` ships with Python.

> Note: the project uses a small, made-up sample dataset for learning purposes.

## Features

| Option | Report | What it shows |
|---|---|---|
| 1 | Overall summary | Delivered orders, revenue, average order value |
| 2 | Revenue by city | Orders and revenue for each city |
| 3 | Restaurant ranking | Restaurants ranked by revenue |
| 4 | Monthly growth | Revenue per month and month-over-month growth % |
| 5 | Cancellation rate | Cancelled orders % by cuisine |
| 6 | Repeat customers | Customers with more than one delivered order |
| 7 | Search by city | All orders from the city you enter |
| 0 | Exit | Closes the program |

## Tech Stack

- Python 3
- SQLite 3.25 or newer (needed for window functions)

## Project Structure

```
food-delivery-analysis/
├── food_delivery_analysis.py   # Menu and report printing
├── food_delivery.sql           # Tables, sample data, report queries
├── .gitignore
└── README.md
```

`food_delivery.db` is created when you run the program and is not committed.

## Database Schema

| Table | Columns |
|---|---|
| customers | customer_id (PK), name, city |
| restaurants | restaurant_id (PK), name, cuisine |
| orders | order_id (PK), customer_id (FK), restaurant_id (FK), order_date, amount, status |

One customer can have many orders, and one restaurant can receive many orders.

## How to Run

```bash
git clone https://github.com/Ashish127-droid/food-delivery-analysis.git
cd food-delivery-analysis
python food_delivery_analysis.py
```

The database is rebuilt from `food_delivery.sql` on every run.

## Sample Output

```
=== Revenue by city ===
city     | orders | revenue
-------- | ------ | -------
Mumbai   | 4      | 2300.0
Pune     | 4      | 2180.0
Amravati | 1      | 210.0
Nagpur   | 1      | 180.0
```

## SQL Concepts Used

- `JOIN`, `GROUP BY`, `HAVING`, `ORDER BY`
- Aggregates: `COUNT`, `SUM`, `AVG`
- Common Table Expression (CTE)
- Window functions: `RANK()`, `LAG()`
- Parameterized query to prevent SQL injection
- Primary key, foreign key and `CHECK` constraints

## Future Improvements

- Load data from a CSV file
- Add, update and delete orders from the menu
- Export reports to a file
- Add a MySQL version

## Author

Ashish: [@Ashish127-droid](https://github.com/Ashish127-droid)
