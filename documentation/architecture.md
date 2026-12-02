# ShopNow – System Architecture

## 1. Overall MVC + DAO Architecture
ShopNow separates responsibilities across four clean layers:

1. **View Layer (`src/main/webapp/*.jsp` & `WEB-INF/jspf/*.jspf`)**:
   - Uses **JSP + JSTL 3.0 + Expression Language (EL)** with zero Java scriptlets (`<% %>`).
   - Reusable fragments (`header.jspf`, `footer.jspf`, `product-card.jspf`, `product-form-fields.jspf`, `admin-nav.jspf`) prevent duplicate markup.
   - CSS3 (`css/style.css`) provides a responsive Amazon/Flipkart-inspired storefront (`en_IN` rupee formatting `₹`), and Vanilla JavaScript (`js/app.js`) provides client-side form validation, carousel controls, live admin image previews, and delete confirmations.

2. **Filter Layer (`com.shopnow.filter`)**:
   - `AuthenticationFilter`: Intercepts `/cart`, `/checkout`, `/orders`, `/order-details`, and `/profile`. Redirects unauthenticated visitors to `/login?redirect=...` and adds `Cache-Control: no-cache, no-store` headers.
   - `AdminAuthorizationFilter`: Intercepts `/admin` and `/admin/*`. Ensures an authenticated user has `role == ADMIN`; otherwise returns HTTP `403 Forbidden` via `error.jsp`.

3. **Controller Layer (`com.shopnow.servlet`)**:
   - Dedicated Servlets (`RegisterServlet`, `LoginServlet`, `LogoutServlet`, `HomeServlet`, `ProductServlet`, `CartServlet`, `CheckoutServlet`, `OrderServlet`, `ProfileServlet`, `AdminServlet`).
   - Validates all incoming parameters on the backend (`ValidationUtil`), delegates database work to DAOs, updates `HttpSession`, and uses **Post-Redirect-Get (PRG)** after mutations to prevent duplicate form submissions on browser refresh.

4. **Model & Data Access Layer (`com.shopnow.model`, `com.shopnow.dao`, `com.shopnow.util`)**:
   - 7 JavaBeans (`User`, `Address`, `Category`, `Product`, `CartItem`, `Order`, `OrderItem`) encapsulate table entities and domain helpers (`Product.getDiscountedPrice()`, `CartItem.getLineTotal()`).
   - 6 DAO classes (`UserDAO`, `AddressDAO`, `CategoryDAO`, `ProductDAO`, `CartDAO`, `OrderDAO`) isolate all SQL and JDBC logic.

---

## 2. Session Management & Security
- **BCrypt Password Hashing (`PasswordUtil.java`)**: Uses `BCrypt.gensalt(10)` so every password has a unique cryptographic salt.
- **Session Fixation Protection (`LoginServlet.java`)**: Invalidates any pre-existing session before creating a fresh `HttpSession` on successful login.
- **Password Scrubbing**: `user.setPassword(null)` is called before placing `User` objects in `HttpSession` or customer lists.
- **No-Cache Headers**: Protected customer and admin routes set `no-cache, no-store` so pressing the browser Back button after `/logout` will not serve stale sensitive pages.

---

## 3. Challenges Faced & Solutions Implemented
1. **Concurrent Stock Overselling During Checkout**:
   - *Challenge*: Two customers checking out the last item simultaneously could drive `stock_quantity` negative.
   - *Solution*: `OrderDAO.placeOrderTransaction()` wraps checkout in a manual JDBC transaction (`setAutoCommit(false)`) using `SELECT ... FOR UPDATE` row locking and conditional stock update (`WHERE stock_quantity >= ?`), calling `rollback()` if any check fails.
2. **Historical Order Price Accuracy**:
   - *Challenge*: Updating a product's price or discount later shouldn't change past order receipts.
   - *Solution*: `order_items.purchase_price` stores the exact discounted selling price computed at checkout time.
3. **Flexible Admin Product Images**:
   - *Challenge*: Admins may want either to upload a local image file or paste an external image URL, while broken URLs must never ruin the UI.
   - *Solution*: `AdminServlet` uses `@MultipartConfig` to handle optional file uploads to `/uploads/` while keeping `imageUrl` support, and every `<img>` tag includes `onerror` fallback to `images/no-image.png`.
4. **Preventing Accidental Category/Product Deletion**:
   - *Challenge*: Deleting a category with products or a product referenced in `order_items` violates foreign keys.
   - *Solution*: `CategoryDAO.hasProducts()` checks before deletion, and `AdminServlet` catches `SQLException` constraint violations to display friendly user-facing alerts instead of crashing.
