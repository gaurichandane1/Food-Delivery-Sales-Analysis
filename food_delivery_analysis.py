"""Food Delivery Sales Analysis - Python + SQL (no pip install needed).
sqlite3 is built into Python."""
import sqlite3

conn = sqlite3.connect("food_delivery.db")
conn.execute("PRAGMA foreign_keys = ON")
cur = conn.cursor()

# 1. Tables + sample data (recreated on every run)
with open("food_delivery.sql", encoding="utf-8") as f:
    cur.executescript(f.read().split("-- PART 2")[0])
conn.commit()


def show(title, sql, params=()):
    """Run a query and print the result as a table."""
    cur.execute(sql, params)
    headers = [c[0] for c in cur.description]
    rows = [[str(v) for v in r] for r in cur.fetchall()]
    widths = [max(len(x) for x in col) for col in zip(headers, *rows)]
    print(f"\n=== {title} ===")
    for row in [headers, ["-" * w for w in widths], *rows]:
        print(" | ".join(v.ljust(w) for v, w in zip(row, widths)))
    if not rows:
        print("No data found")


REPORTS = {
 "1": ("Overall summary", """
    SELECT COUNT(*) AS total_orders, SUM(amount) AS revenue,
           ROUND(AVG(amount),2) AS avg_order
    FROM orders WHERE status='Delivered'"""),
 "2": ("Revenue by city", """
    SELECT c.city, COUNT(*) AS orders, SUM(o.amount) AS revenue
    FROM orders o JOIN customers c USING (customer_id)
    WHERE o.status='Delivered'
    GROUP BY c.city ORDER BY revenue DESC"""),
 "3": ("Restaurant ranking", """
    SELECT r.name, SUM(o.amount) AS revenue,
           RANK() OVER (ORDER BY SUM(o.amount) DESC) AS position
    FROM orders o JOIN restaurants r USING (restaurant_id)
    WHERE o.status='Delivered'
    GROUP BY r.restaurant_id ORDER BY position"""),
 "4": ("Monthly growth", """
    WITH m AS (
        SELECT strftime('%Y-%m', order_date) AS month, SUM(amount) AS revenue
        FROM orders WHERE status='Delivered' GROUP BY month)
    SELECT month, revenue,
           COALESCE(ROUND((revenue - LAG(revenue) OVER (ORDER BY month)) * 100.0
                 / LAG(revenue) OVER (ORDER BY month), 1), '-') AS growth_pct
    FROM m ORDER BY month"""),
 "5": ("Cancellation rate by cuisine", """
    SELECT r.cuisine,
           ROUND(100.0 * SUM(o.status='Cancelled') / COUNT(*), 1) AS cancel_pct
    FROM orders o JOIN restaurants r USING (restaurant_id)
    GROUP BY r.cuisine ORDER BY cancel_pct DESC"""),
 "6": ("Repeat customers", """
    SELECT c.name, COUNT(*) AS orders, SUM(o.amount) AS spent
    FROM orders o JOIN customers c USING (customer_id)
    WHERE o.status='Delivered'
    GROUP BY c.customer_id HAVING COUNT(*) > 1 ORDER BY spent DESC"""),
}

while True:
    print("\n----- Food Delivery Analysis -----")
    for key, (title, _) in REPORTS.items():
        print(f"{key}. {title}")
    print("7. Search orders by city\n0. Exit")
    choice = input("Choice: ").strip()

    if choice == "0":
        break
    elif choice in REPORTS:
        show(*REPORTS[choice])
    elif choice == "7":
        city = input("City: ").strip()
        show(f"Orders from {city}", """
            SELECT o.order_id, c.name, o.order_date, o.amount, o.status
            FROM orders o JOIN customers c USING (customer_id)
            WHERE c.city = ? COLLATE NOCASE""", (city,))
    else:
        print("Invalid choice")

conn.close()
