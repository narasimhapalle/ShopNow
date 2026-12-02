# ShopNow – Database Design (`shopnow_db`)

## 1. Entity Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ ADDRESSES : "owns"
    USERS ||--o{ CART_ITEMS : "adds"
    USERS ||--o{ ORDERS : "places"
    CATEGORIES ||--o{ PRODUCTS : "groups"
    PRODUCTS ||--o{ CART_ITEMS : "referenced_in"
    PRODUCTS ||--o{ ORDER_ITEMS : "sold_in"
    ADDRESSES ||--o{ ORDERS : "ships_to"
    ORDERS ||--|{ ORDER_ITEMS : "contains"

    USERS {
        int user_id PK
        varchar full_name
        varchar email UK
        varchar phone
        varchar password
        enum role
        timestamp created_at
    }
    ADDRESSES {
        int address_id PK
        int user_id FK
        varchar address_line
        varchar city
        varchar state
        varchar pincode
        varchar country
    }
    CATEGORIES {
        int category_id PK
        varchar category_name UK
        varchar description
    }
    PRODUCTS {
        int product_id PK
        int category_id FK
        varchar product_name
        text description
        decimal price
        decimal discount
        int stock_quantity
        varchar image_url
        timestamp created_at
    }
    CART_ITEMS {
        int cart_item_id PK
        int user_id FK
        int product_id FK
        int quantity
    }
    ORDERS {
        int order_id PK
        int user_id FK
        int address_id FK
        decimal total_amount
        varchar payment_method
        varchar payment_status
        varchar order_status
        timestamp ordered_at
    }
    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal purchase_price
    }
```

---

## 2. Primary Keys, Foreign Keys & Normalization
- **1NF / 2NF / 3NF Normalization**: Every table has an atomic `AUTO_INCREMENT` surrogate primary key, non-key attributes depend solely on the primary key, and transitive dependencies are eliminated (e.g., `products.category_id` references `categories`, `orders.address_id` references `addresses`, `order_items.purchase_price` snapshots historical selling price).
- **Monetary Precision**: Prices (`price`, `total_amount`, `purchase_price`) use `DECIMAL(10, 2)` instead of `FLOAT`/`DOUBLE` to avoid floating-point rounding inaccuracies.
- **Unique Constraints**:
  - `users.email` (`UNIQUE`) prevents duplicate user registrations.
  - `categories.category_name` (`UNIQUE`) prevents duplicate category names.
  - `cart_items(user_id, product_id)` (`UNIQUE`) ensures one row per product per user cart, allowing atomic `INSERT ... ON DUPLICATE KEY UPDATE`.
- **Referential Integrity (`ON DELETE`)**:
  - `addresses`, `cart_items` → `ON DELETE CASCADE` when a user is deleted.
  - `order_items` → `ON DELETE CASCADE` when an order is deleted, `ON DELETE RESTRICT` on `product_id` so ordered products cannot silently vanish from historical receipts.
  - `products.category_id` → `ON DELETE RESTRICT` so categories containing products cannot be deleted accidentally.

---

## 3. Key SQL Joins & Queries Used in DAOs

### A. Product Catalog + Category Name (`ProductDAO.java`)
```sql
SELECT p.product_id, p.category_id, c.category_name, p.product_name, p.description,
       p.price, p.discount, p.stock_quantity, p.image_url, p.created_at
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
WHERE (p.product_name LIKE ? OR p.description LIKE ? OR c.category_name LIKE ?)
  AND p.category_id = ?
ORDER BY (p.price * (100 - p.discount) / 100) ASC;
```
*Why `INNER JOIN`?* Every product belongs to a category, and sorting by effective discounted price happens directly inside MySQL.

### B. Best Sellers Ranking (`ProductDAO.findBestSellers`)
```sql
SELECT p.product_id, p.category_id, c.category_name, p.product_name, p.description,
       p.price, p.discount, p.stock_quantity, p.image_url, p.created_at,
       COALESCE(SUM(oi.quantity), 0) AS total_sold
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id
ORDER BY total_sold DESC, p.stock_quantity ASC, p.product_id ASC
LIMIT ?;
```
*Why `LEFT JOIN`?* Products with zero orders still appear with `total_sold = 0` via `COALESCE`, rather than being excluded.

### C. Shopping Cart View (`CartDAO.findByUserId`)
```sql
SELECT ci.cart_item_id, ci.user_id, ci.product_id, ci.quantity,
       p.category_id, c.category_name, p.product_name, p.description,
       p.price, p.discount, p.stock_quantity, p.image_url, p.created_at
FROM cart_items ci
INNER JOIN products p ON ci.product_id = p.product_id
INNER JOIN categories c ON p.category_id = c.category_id
WHERE ci.user_id = ?
ORDER BY ci.cart_item_id DESC;
```

### D. Order Details with Customer & Shipping Address (`OrderDAO.findByIdAndUser`)
```sql
SELECT o.order_id, o.user_id, o.address_id, o.total_amount, o.payment_method,
       o.payment_status, o.order_status, o.ordered_at,
       u.full_name, u.email, u.phone,
       CONCAT(a.address_line, ', ', a.city, ', ', a.state, ' - ', a.pincode, ', ', a.country) AS shipping_address
FROM orders o
INNER JOIN users u ON o.user_id = u.user_id
INNER JOIN addresses a ON o.address_id = a.address_id
WHERE o.order_id = ? AND o.user_id = ?;
```
Notice `AND o.user_id = ?` enforces **row-level ownership** in SQL so a customer can never view another customer's order.
