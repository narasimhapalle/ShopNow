# ShopNow – JDBC Connectivity & Transaction Management

## 1. How Java Communicates with MySQL
ShopNow uses the **Type-4 Pure Java JDBC Driver** (`com.mysql.cj.jdbc.Driver` from `mysql-connector-j-9.2.0.jar`).

The communication pipeline works in 5 steps (`DBConnection.java` + DAOs):
1. **Load Configuration & Driver**: In `DBConnection`'s `static` initializer block, `db.properties` is loaded from the classpath (`src/main/resources/db.properties`) and `Class.forName("com.mysql.cj.jdbc.Driver")` registers the MySQL driver with `DriverManager`.
2. **Open Connection**: `DriverManager.getConnection(url, username, password)` opens a TCP socket connection to MySQL (`localhost:3306/shopnow_db`) and returns a `Connection` object.
3. **Prepare Parameterized SQL**: `conn.prepareStatement(sql)` pre-compiles the SQL template on MySQL with `?` placeholders. Values bound via `ps.setString(...)`, `ps.setInt(...)`, `ps.setBigDecimal(...)` are sent separately from the SQL syntax, **completely preventing SQL injection**.
4. **Execute Query or Update**:
   - `ps.executeQuery()` runs `SELECT` statements and returns a `ResultSet` cursor.
   - `ps.executeUpdate()` runs `INSERT`, `UPDATE`, or `DELETE` statements and returns the affected row count (`int`).
   - `Statement.RETURN_GENERATED_KEYS` + `ps.getGeneratedKeys()` retrieves `AUTO_INCREMENT` IDs (`user_id`, `product_id`, `order_id`).
5. **Automatic Resource Cleanup (`try-with-resources`)**: Because `Connection`, `PreparedStatement`, and `ResultSet` implement `AutoCloseable`, wrapping them in `try (...)` guarantees they are closed in reverse order even if a `SQLException` is thrown.

---

## 2. JDBC Transaction Management (`OrderDAO.placeOrderTransaction`)
Checkout modifies multiple tables (`orders`, `order_items`, `products`, `cart_items`). If `stock_quantity` update fails after inserting into `orders`, leaving partial rows would corrupt the database.

Therefore, `OrderDAO.placeOrderTransaction(int userId, int addressId, String paymentMethod)` manages the transaction manually:

```java
conn = DBConnection.getConnection();
conn.setAutoCommit(false); // Begin atomic transaction

// 1. Read cart items and lock product rows with SELECT ... FOR UPDATE
// 2. Validate stock >= quantity and calculate totalAmount on backend
// 3. INSERT INTO orders (...) and retrieve generated orderId
// 4. Batch INSERT INTO order_items (locking purchase_price)
// 5. UPDATE products SET stock_quantity = stock_quantity - ? WHERE product_id = ? AND stock_quantity >= ?
// 6. DELETE FROM cart_items WHERE user_id = ?

conn.commit(); // Persist all changes together
```

### Rollback Handling
If stock is insufficient, cart is empty, or any `SQLException` occurs:
```java
catch (SQLException | RuntimeException e) {
    if (conn != null) {
        conn.rollback(); // Undo orders, order_items, and stock changes
    }
    throw e;
} finally {
    if (conn != null) {
        conn.setAutoCommit(true);
        conn.close();
    }
}
```
This guarantees **ACID Atomicity** ("all or nothing").
