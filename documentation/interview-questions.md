# ShopNow – 45+ Java Full-Stack Interview Questions & Answers

Every answer below references the **actual ShopNow codebase** (`com.shopnow.*`, JSPs, and `shopnow_db`).

---

## Core Java, OOP & Design Patterns

### 1. How did you apply OOP principles in ShopNow?
- **Encapsulation**: Model classes (`Product`, `User`, `Order`) keep fields `private` and expose validated/formatted access through getters/setters and domain methods like `Product.getDiscountedPrice()` and `User.isAdmin()`.
- **Abstraction**: Servlets call high-level DAO methods like `orderDAO.placeOrderTransaction(...)` without knowing SQL or JDBC internals.
- **Single Responsibility**: Filters handle security, Servlets handle HTTP flow, DAOs handle SQL, and JSPs handle presentation.

### 2. Why did you use `BigDecimal` instead of `double` for prices?
- `double` uses binary floating-point arithmetic, which causes rounding errors (e.g., `0.1 + 0.2 = 0.30000000000000004`).
- In `Product.java`, `CartItem.java`, `Order.java`, and `OrderDAO.java`, monetary values use `BigDecimal` with `RoundingMode.HALF_UP` and `DECIMAL(10,2)` in MySQL so rupee/paisa totals match exactly.

### 3. Explain the DAO (Data Access Object) Design Pattern in your project.
- **Definition**: A structural pattern that isolates persistence logic behind clean Java CRUD methods.
- **In ShopNow**: `UserDAO`, `AddressDAO`, `CategoryDAO`, `ProductDAO`, `CartDAO`, and `OrderDAO` contain all `PreparedStatement` queries and return Model JavaBeans (`List<Product>`, `Order`, etc.) to Servlets. If we later switch databases or add connection pooling, Servlets and JSPs remain unchanged.

### 4. Explain the MVC Architecture in ShopNow.
- **Model**: `com.shopnow.model.*` JavaBeans + `com.shopnow.dao.*` data layer.
- **View**: JSP pages (`home.jsp`, `products.jsp`, `cart.jsp`, etc.) using JSTL & EL.
- **Controller**: Servlets (`HomeServlet`, `ProductServlet`, `CartServlet`, etc.) that receive requests, invoke DAOs, attach model objects to request/session scope, and forward/redirect to views.

### 5. Why are `DBConnection`, `PasswordUtil`, and `ValidationUtil` declared `final` with `private` constructors?
- They are stateless utility classes exposing only `static` helper methods. Making them `final` with a `private` constructor prevents accidental instantiation or subclassing.

---

## Servlets, Filters & Session Management

### 6. Walk through the Servlet lifecycle in Apache Tomcat 10.1.
1. Tomcat loads the Servlet class and calls `init()` once.
2. Each incoming HTTP request runs in a separate worker thread calling `service()`, which routes to `doGet()` or `doPost()`.
3. On server shutdown or WAR undeploy, Tomcat calls `destroy()` once.

### 7. Why should you NEVER store request-specific data in Servlet instance variables?
- Tomcat creates **only one instance** of each Servlet (`ProductServlet`, `CartServlet`, etc.) shared across all concurrent users. Instance fields are not thread-safe; per-request data belongs in local variables, `HttpServletRequest`, or `HttpSession`.

### 8. Difference between `RequestDispatcher.forward()` and `HttpServletResponse.sendRedirect()`?
- **`forward()`**: Server-side transfer within the same request; browser URL doesn't change; request attributes (`req.setAttribute(...)`) are preserved. Used in `HomeServlet` → `home.jsp`.
- **`sendRedirect()`**: Sends HTTP `302` back to the browser, triggering a new `GET` request; URL changes; request attributes are lost. Used after `POST` operations in `CartServlet` and `CheckoutServlet`.

### 9. What is the Post-Redirect-Get (PRG) pattern and where did you use it?
- **PRG** prevents duplicate form submissions if a user presses Refresh (F5) after a `POST`.
- In `CartServlet.doPost()` (`action=add`), `CheckoutServlet.doPost()`, `RegisterServlet.doPost()`, and `AdminServlet.doPost()`, after updating MySQL, we call `resp.sendRedirect(...)` instead of forwarding directly to a JSP.

### 10. Why did you migrate/use `jakarta.servlet.*` instead of `javax.servlet.*`?
- Apache Tomcat 10.1 implements **Jakarta EE 10** (Servlet 6.0 / JSP 3.1), which moved API packages from `javax.servlet.*` to `jakarta.servlet.*`. Using `javax.*` would cause `NoClassDefFoundError` on Tomcat 10.1.

### 11. How do Servlet Filters work in ShopNow?
- Filters intercept requests *before* the Servlet executes.
- `AuthenticationFilter` checks `session != null && session.getAttribute("user") != null` for `/cart`, `/checkout`, `/orders`, `/order-details`, and `/profile`.
- `AdminAuthorizationFilter` additionally verifies `user.isAdmin()` for `/admin*`, returning `403 Forbidden` if a customer tries to access admin routes.

### 12. How did you handle Session Management and Session Fixation?
- Upon login in `LoginServlet.doPost()`, if an old session exists (`req.getSession(false)`), we call `oldSession.invalidate()` and create a fresh session (`req.getSession(true)`), issuing a new `JSESSIONID` cookie. We then store the `User` (with `password` set to `null`) and `cartCount` in the session.

### 13. Why do `AuthenticationFilter` and `AdminAuthorizationFilter` set `Cache-Control: no-cache, no-store`?
- Without no-cache headers, clicking the browser **Back** button after logging out could display a cached copy of `/profile` or `/admin`. Those headers force the browser to re-request the page from Tomcat, which triggers the filter redirect to `/login`.

### 14. How does file upload work in `AdminServlet`?
- `AdminServlet` is annotated with `@MultipartConfig(maxFileSize = 5MB)`.
- In `populateAndValidateProduct()`, `req.getPart("imageFile")` reads the uploaded binary stream, validates the extension (`.jpg`, `.jpeg`, `.png`, `.webp`, `.gif`), generates a unique filename with `UUID`, and copies it into `/uploads/` via `Files.copy(...)`.

### 15. How is `web.xml` used alongside `@WebServlet` annotations?
- `@WebServlet` and `@WebFilter` define URL mappings right on Java classes, while `WEB-INF/web.xml` configures global container settings: `<welcome-file>index.jsp</welcome-file>`, `<session-timeout>30</session-timeout>`, and `<error-page>` mappings for `404`, `500`, and `Throwable`.

---

## JSP, JSTL & Frontend

### 16. How does a JSP page execute internally?
- Tomcat's Jasper compiler translates `.jsp` into a `.java` Servlet class, compiles it to `.class`, and executes `_jspService()` to stream dynamic HTML.

### 17. Why did you avoid Java scriptlets (`<% ... %>`) in JSPs?
- Scriptlets mix Java business logic into HTML, making pages hard to debug and maintain. Using **JSTL** (`<c:forEach>`, `<c:if>`, `<fmt:formatNumber>`) and **EL** (`${product.productName}`) keeps JSPs clean and readable.

### 18. How do you prevent Cross-Site Scripting (XSS) in JSPs?
- We wrap user-controlled and database strings inside `<c:out value="${...}"/>`, which automatically HTML-escapes characters like `<`, `>`, `&`, and `"`.

### 19. Why use `<%@ include file="/WEB-INF/jspf/header.jspf" %>`?
- Placing reusable header, footer, and product-card fragments inside `/WEB-INF/jspf/` keeps them private (cannot be requested directly via URL) and avoids duplicating navbar/card HTML across 15+ JSPs.

### 20. How do you format Indian Rupees (`₹`) in JSPs?
- In `header.jspf`, `<fmt:setLocale value="en_IN"/>` sets the locale, and prices are rendered with `&#8377;<fmt:formatNumber value="${p.discountedPrice}" type="number" minFractionDigits="2" maxFractionDigits="2"/>`.

### 21. How did you implement image fallback when an image URL fails to load?
- Every `<img>` in `product-card.jspf`, `product-details.jsp`, `cart.jsp`, `order-details.jsp`, and `manage-products.jsp` uses `onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';"`. Setting `this.onerror=null` prevents infinite error loops if the fallback itself ever fails.

### 22. Why do you validate forms in both JavaScript (`app.js`) and Java (`ValidationUtil`)?
- JavaScript validation provides instant user feedback without a network round-trip, **but anyone can bypass JS** using curl, Postman, or browser DevTools. Therefore, `RegisterServlet`, `CartServlet`, `CheckoutServlet`, `ProfileServlet`, and `AdminServlet` always re-validate every input on the server.

---

## JDBC & MySQL Database

### 23. Explain how `DBConnection.java` connects to MySQL.
- On class load, a `static` block reads `db.properties` and loads `com.mysql.cj.jdbc.Driver`. When `DBConnection.getConnection()` is called, `DriverManager.getConnection(url, user, password)` returns an active `java.sql.Connection`.

### 24. What is the difference between `Statement` and `PreparedStatement`?
- `Statement` compiles raw SQL every execution and is vulnerable to SQL injection when concatenating strings.
- `PreparedStatement` pre-compiles parameterized SQL (`?` placeholders), prevents SQL injection by separating code from data, and improves performance on repeated queries.

### 25. Difference between `executeQuery()` and `executeUpdate()`?
- `executeQuery()` executes `SELECT` queries and returns a `ResultSet`.
- `executeUpdate()` executes `INSERT`, `UPDATE`, or `DELETE` statements and returns an `int` (number of affected rows).

### 26. How do you retrieve an auto-generated primary key after `INSERT`?
- Pass `Statement.RETURN_GENERATED_KEYS` to `conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)`, call `ps.executeUpdate()`, and read the new ID from `ps.getGeneratedKeys()`. Used in `UserDAO`, `AddressDAO`, `CategoryDAO`, `ProductDAO`, and `OrderDAO`.

### 27. Why is `try-with-resources` critical in JDBC?
- Leaving `Connection`, `PreparedStatement`, or `ResultSet` open causes connection leaks that eventually exhaust MySQL's connection limit. `try (Connection conn = ...; PreparedStatement ps = ...)` guarantees `.close()` is called automatically even if an exception occurs.

### 28. Walk through JDBC Transaction Management in `OrderDAO.placeOrderTransaction()`.
1. Call `conn.setAutoCommit(false)`.
2. Query `cart_items JOIN products ... FOR UPDATE` to lock stock rows.
3. Validate `stock_quantity >= quantity` and compute total on backend.
4. Insert into `orders` and batch-insert into `order_items`.
5. Decrement `products.stock_quantity` and delete `cart_items`.
6. Call `conn.commit()`.
7. Inside `catch`, call `conn.rollback()` if anything fails, and restore `conn.setAutoCommit(true)` + `conn.close()` in `finally`.

### 29. Why do you use `SELECT ... FOR UPDATE` during checkout?
- It places an InnoDB exclusive row lock on the selected product rows inside the transaction, preventing two concurrent checkout requests from reading stale stock counts and overselling the same item.

### 30. What is `ON DUPLICATE KEY UPDATE` in `CartDAO.addOrIncrement()`?
- Because `cart_items` has `UNIQUE(user_id, product_id)`, `INSERT INTO cart_items ... ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity)` atomically inserts a new cart row or increments quantity if the product is already in that user's cart—in a single SQL query.

### 31. Explain the difference between `INNER JOIN` and `LEFT JOIN` with examples from ShopNow.
- `INNER JOIN` returns only matching rows: in `ProductDAO`, `products INNER JOIN categories` fetches every product with its category name.
- `LEFT JOIN` keeps all rows from the left table even without matches on the right: in `ProductDAO.findBestSellers()`, `products LEFT JOIN order_items` ensures products with zero sales still appear with `COALESCE(SUM(oi.quantity), 0) = 0`.

### 32. Why does `order_items` store `purchase_price` when `products` already has `price` and `discount`?
- Product prices and discounts change over time. Storing `purchase_price` snapshots the exact price the customer paid at checkout so historical invoices stay accurate forever.

### 33. Why use `ON DELETE RESTRICT` on `order_items.product_id` and `products.category_id`?
- It preserves referential integrity: an Admin cannot delete a category that still has products or delete a product that exists in past customer orders, protecting historical records.

### 34. What indexes did you create in `schema.sql` and why?
- `idx_products_category` (speeds up category filtering), `idx_products_name` (supports catalog lookups), `idx_orders_user` (speeds up `My Orders` history), and `idx_addresses_user` (speeds up address retrieval), in addition to automatic indexes on primary keys and `UNIQUE` columns (`users.email`, `categories.category_name`).

---

## Security & Business Rules

### 35. How are passwords stored and verified?
- `PasswordUtil.hashPassword()` uses `BCrypt.hashpw(plain, BCrypt.gensalt(10))`, producing a 60-character salted hash (`$2a$10$...`). `LoginServlet` and `ProfileServlet` verify credentials with `BCrypt.checkpw(plain, storedHash)`.

### 36. Why BCrypt instead of MD5 or SHA-256 for passwords?
- MD5/SHA-256 are fast general-purpose hashes vulnerable to GPU brute-forcing and rainbow tables. BCrypt includes a random per-user salt and an adaptive work factor (`2^10` rounds), making brute-force attacks exponentially slower.

### 37. How do you prevent price tampering during checkout?
- Even if a malicious user edits HTML/form data in the browser, `CheckoutServlet` does **not** accept prices or totals from the request. `OrderDAO.placeOrderTransaction()` reads the real `price` and `discount` directly from `products` in MySQL and computes `total_amount` on the server.

### 38. How do you prevent Insecure Direct Object Reference (IDOR) on orders and addresses?
- `OrderDAO.findByIdAndUser(orderId, userId)`, `AddressDAO.findByIdAndUserId(addressId, userId)`, and `CartDAO.updateQuantity(userId, cartItemId, qty)` all include `AND user_id = ?` in the SQL `WHERE` clause using the `userId` from `HttpSession`. Even if Rahul changes `?id=2` in the URL, he cannot view Priya's order.

### 39. How does `AdminServlet` prevent unauthorized access?
- Two layers: `AdminAuthorizationFilter` blocks any non-`ADMIN` session before `AdminServlet` is even invoked, and `LoginServlet` only grants the `ADMIN` role from the database `users.role` column.

### 40. How do you handle unexpected errors cleanly without exposing stack traces?
- `web.xml` maps `404`, `500`, and `java.lang.Throwable` to `/error.jsp`, which displays a user-friendly message inside the ShopNow layout instead of leaking raw SQL or Java stack traces.

---

## Build, Deployment & Architecture Trade-offs

### 41. Why use Maven (`pom.xml`) and Maven Wrapper (`mvnw`)?
- Maven standardizes directory layout (`src/main/java`, `src/main/webapp`), resolves transitive dependencies (`jbcrypt`, `jakarta.jstl`, `mysql-connector-j`), compiles with `--release 17`, and packages `ShopNow.war`. The Maven Wrapper guarantees anyone can build the project even without Maven pre-installed.

### 42. Why is `jakarta.servlet-api` scoped as `<scope>provided</scope>` in `pom.xml`?
- Apache Tomcat 10.1 already provides the Servlet and JSP API JARs at runtime. Marking them `provided` makes them available at compile time without bundling conflicting duplicates inside `WEB-INF/lib`.

### 43. What happens if `cart_items` stock changes while an item is sitting in the user's cart?
- `CartServlet.doGet()` checks `p.getStockQuantity() < item.getQuantity()`, displays a warning, and disables the Checkout button. As a second line of defense, `OrderDAO.placeOrderTransaction()` re-checks stock inside `FOR UPDATE` and rolls back if stock dropped before checkout completed.

### 44. How would you scale ShopNow for high traffic in production?
1. Replace `DriverManager.getConnection()` in `DBConnection` with a **JDBC Connection Pool** (e.g., Apache DBCP2 or Tomcat JNDI `DataSource` / HikariCP) to reuse connections instead of opening a new TCP handshake per query.
2. Move uploaded product images from `/uploads/` inside the exploded WAR to external object storage (e.g., S3) or a persistent disk path outside Tomcat `webapps`.
3. Add pagination (`LIMIT ? OFFSET ?`) to `ProductDAO.searchAndFilter()` and `OrderDAO.findAllOrders()`.

### 45. What is the difference between `doGet()` and `doPost()` in HTTP and in your Servlets?
- `doGet()` handles idempotent read operations (loading `/home`, searching `/products`, viewing `/cart` or `/orders`) where parameters are visible in the URL and bookmarkable.
- `doPost()` handles state-changing operations (registration, login, adding to cart, placing an order, admin CRUD) where payloads travel in the HTTP request body.
