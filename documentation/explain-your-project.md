# How to Explain "ShopNow" in an Interview

Use the **60-second summary** first; if the interviewer asks you to go deeper, continue with the **3-minute technical walkthrough**.

---

## 1. 60-Second Elevator Pitch
> "I built **ShopNow**, a full-stack e-commerce web application inspired by Amazon and Flipkart, using **Core Java 17, Jakarta Servlets, JSP, JSTL, JDBC, and MySQL** on **Apache Tomcat 10.1**.
>
> I intentionally used traditional Java web technologies without Spring Boot or Hibernate so I could master the Servlet lifecycle, `HttpSession`, Servlet Filters, DAO design pattern, `PreparedStatement`, SQL joins, and manual JDBC transactions.
>
> It supports two roles: **Customers** can register with BCrypt-hashed passwords, browse 8 dynamic homepage sections, search/filter/sort products, manage a stock-validated shopping cart, place Cash-on-Delivery orders backed by an atomic JDBC transaction, and track their order history. **Admins** access a role-protected dashboard to view live sales KPIs, manage products (with both local image upload and image URL support), manage categories, inspect customers, and update order statuses."

---

## 2. 3-Minute Technical Walkthrough

### Step 1: Architecture & Project Structure
"I followed the **MVC + DAO** pattern inside a Maven WAR project (`pom.xml` targeting Java 17 and Jakarta EE 10 for Tomcat 10.1):
- **Model (`com.shopnow.model`)**: 7 JavaBeans (`User`, `Address`, `Category`, `Product`, `CartItem`, `Order`, `OrderItem`) matching my 7 normalized MySQL tables in `shopnow_db`.
- **DAO (`com.shopnow.dao`)**: 6 DAO classes using `DBConnection`, `PreparedStatement`, and `try-with-resources` so zero SQL sits inside Servlets or JSPs.
- **Controller (`com.shopnow.servlet`)**: 10 focused Servlets (`RegisterServlet`, `LoginServlet`, `HomeServlet`, `ProductServlet`, `CartServlet`, `CheckoutServlet`, `OrderServlet`, `ProfileServlet`, `AdminServlet`, `LogoutServlet`).
- **Filters (`com.shopnow.filter`)**: `AuthenticationFilter` protects customer routes (`/cart`, `/checkout`, `/orders`, `/profile`) and `AdminAuthorizationFilter` protects `/admin` with HTTP `403`."

### Step 2: Security & Validation
"Passwords are never stored in plain text—`PasswordUtil` hashes them with **BCrypt** (`jBCrypt`). On login, `LoginServlet` invalidates the old session and creates a new `HttpSession` to prevent session fixation, and removes the password hash before storing the `User` bean in session. Every form has client-side JavaScript validation in `app.js` for immediate UX feedback, and strict server-side validation in `ValidationUtil` inside the Servlets."

### Step 3: Transactional Checkout (Highlight This!)
"My favorite part of the backend is `OrderDAO.placeOrderTransaction()`. During Cash-on-Delivery checkout, I disable auto-commit (`conn.setAutoCommit(false)`), lock the customer's cart products using `SELECT ... FOR UPDATE`, verify `stock_quantity >= quantity`, calculate the discounted total strictly on the server (never trusting client prices), insert the row into `orders`, batch-insert `order_items` locking the `purchase_price`, decrement `products.stock_quantity`, and clear `cart_items`. If anything fails, `conn.rollback()` restores the database cleanly; otherwise `conn.commit()` persists everything atomically."

### Step 4: Frontend & Media
"All JSP pages use **JSTL 3.0 and EL** without scriptlets, sharing reusable fragments (`header.jspf`, `footer.jspf`, `product-card.jspf`). Product prices use `DECIMAL(10,2)` in MySQL and `BigDecimal` in Java, formatted in Indian Rupees (`₹`) with `en_IN` grouping. All product images are stored locally with fallback handling (`no-image.png`), and the Admin product form supports both multipart file uploads (`@MultipartConfig`) and external URLs."

---

## 3. Common Follow-Up Prompts & Crisp Answers
- **Why not Spring Boot?** "I wanted strong fundamentals in raw Servlets, Filters, JDBC connections, and manual transaction rollbacks first—knowing what happens under the hood makes me much better at debugging Spring and JPA."
- **How do you prevent one customer from seeing another's orders?** "In `OrderServlet` and `OrderDAO.findByIdAndUser(orderId, userId)`, the SQL query filters by `WHERE o.order_id = ? AND o.user_id = ?`, using the `userId` from `HttpSession`, never from a hidden form field."
- **How do you prevent SQL Injection?** "Every DAO uses `PreparedStatement` with `?` parameterized bindings; user input is never concatenated into SQL strings."
