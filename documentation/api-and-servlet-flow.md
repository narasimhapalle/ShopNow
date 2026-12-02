# ShopNow – Servlet Lifecycle, JSP Working & Request-Response Flows

## 1. Servlet Request-Response Lifecycle
When Apache Tomcat 10.1 receives an HTTP request matching a `@WebServlet` pattern:
1. **Instantiation & `init()`**: Tomcat loads the Servlet class once (singleton instance) and calls `init(ServletConfig)` once at startup/first request.
2. **Thread Dispatch & `service()`**: For each request, Tomcat assigns a worker thread and calls `service(HttpServletRequest, HttpServletResponse)`, which dispatches to `doGet()` or `doPost()`. (Because Servlets are shared across threads, ShopNow stores zero mutable request state in Servlet instance fields—only stateless DAO objects.)
3. **Filter Chain Execution**: Before reaching the Servlet, `AuthenticationFilter` or `AdminAuthorizationFilter` runs `doFilter()`.
4. **Destruction (`destroy()`)**: Called once when Tomcat undeploys `ShopNow.war` or shuts down.

---

## 2. How JSP Works Under the Hood
A JSP (`home.jsp`, `cart.jsp`, etc.) is **not** served as plain HTML:
1. On the first request (or update), Tomcat's **Jasper** engine translates the `.jsp` file into a Java Servlet source file (`home_jsp.java`).
2. Jasper compiles it into bytecode (`home_jsp.class`).
3. When a Servlet forwards via `req.getRequestDispatcher("/home.jsp").forward(req, resp)`, Jasper executes `_jspService()`, evaluates **EL expressions** (`${p.discountedPrice}`) and **JSTL tags** (`<c:forEach>`, `<c:if>`, `<fmt:formatNumber>`), and writes the resulting HTML to the HTTP response buffer.

---

## 3. Core End-to-End Application Flows

### A. Registration & Login Flow
1. `GET /register` → `RegisterServlet.doGet()` → forwards to `register.jsp`.
2. `POST /register` → JS validates form → `RegisterServlet.doPost()` validates fields via `ValidationUtil`, checks `UserDAO.emailExists()`, hashes password via `PasswordUtil.hashPassword()`, inserts `CUSTOMER` row, redirects to `/login?registered=true`.
3. `POST /login` → `LoginServlet.doPost()` fetches `UserDAO.findByEmail()`, verifies `BCrypt.checkpw()`, clears `password` field, rotates `HttpSession`, loads `cartCount`, and redirects `ADMIN` → `/admin` or `CUSTOMER` → `/home`.

### B. Product Browsing & Search Flow
1. `GET /` (`index.jsp`) forwards to `/home` → `HomeServlet` loads 7 categories + 8 curated sections from `ProductDAO` → forwards to `home.jsp`.
2. `GET /products?q=Laptop&categoryId=1&sort=price_asc` → `ProductServlet` executes `ProductDAO.searchAndFilter()` → forwards to `products.jsp`.
3. `GET /product?id=1` → `ProductServlet` loads `Product` + up to 4 related category items → forwards to `product-details.jsp`.

### C. Shopping Cart Flow
1. `AuthenticationFilter` verifies `session.getAttribute("user")`.
2. `POST /cart` (`action=add|increase|decrease|update|remove|clear`) → `CartServlet` checks stock against `ProductDAO.findById()`, updates `cart_items`, refreshes `session.cartCount`, and redirects to `/cart` (PRG).
3. `GET /cart` → `CartServlet` fetches `CartDAO.findByUserId()`, calculates MRP total, savings, and selling total on the backend, and forwards to `cart.jsp`.

### D. Checkout & Order Placement Flow
1. `GET /checkout` → `CheckoutServlet` verifies cart is non-empty, loads `AddressDAO.findByUserId()`, and forwards to `checkout.jsp`.
2. `POST /checkout` → `CheckoutServlet` validates address ownership (or saves new address), calls `OrderDAO.placeOrderTransaction()`, resets `cartCount = 0`, and redirects to `/order-details?id=<orderId>&placed=true`.

### E. Admin Dashboard & Management Flow
1. `AdminAuthorizationFilter` verifies `user != null && user.isAdmin()` (else `403`).
2. `GET /admin` → `AdminServlet` loads KPI counts (`totalProducts`, `totalCustomers`, `totalOrders`, `totalSales`) and recent orders into `admin-dashboard.jsp`.
3. `POST /admin` (`action=createProduct|updateProduct|deleteProduct|createCategory|updateCategory|deleteCategory|updateOrderStatus`) updates MySQL and redirects back cleanly.

---

## 4. Complete Route Table
| URL Pattern | Method | Filter | Controller | Target View |
|---|---|---|---|---|
| `/`, `/home` | GET | Public | `HomeServlet` | `home.jsp` |
| `/products`, `/product` | GET | Public | `ProductServlet` | `products.jsp`, `product-details.jsp` |
| `/register` | GET, POST | Public | `RegisterServlet` | `register.jsp` |
| `/login` | GET, POST | Public | `LoginServlet` | `login.jsp` |
| `/logout` | GET, POST | Public | `LogoutServlet` | Redirects to `/login` |
| `/cart` | GET, POST | `AuthenticationFilter` | `CartServlet` | `cart.jsp` |
| `/checkout` | GET, POST | `AuthenticationFilter` | `CheckoutServlet` | `checkout.jsp` |
| `/orders`, `/order-details` | GET | `AuthenticationFilter` | `OrderServlet` | `orders.jsp`, `order-details.jsp` |
| `/profile` | GET, POST | `AuthenticationFilter` | `ProfileServlet` | `profile.jsp` |
| `/admin` | GET, POST | `AdminAuthorizationFilter` | `AdminServlet` | `admin-dashboard.jsp`, `manage-*.jsp`, `add/edit-product.jsp` |
