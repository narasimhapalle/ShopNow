# ShopNow – Java Full-Stack E-Commerce Web Application

> **"Everything You Love, One Click Away."**

ShopNow is a full-stack e-commerce web application inspired by Amazon and Flipkart, built using **Core Java 17, Jakarta Servlets, JSP, JSTL, JDBC, and MySQL** on **Apache Tomcat 10.1**. It follows traditional **MVC + DAO** architecture without heavy frameworks so every layer—HTTP lifecycle, session management, SQL joins, JDBC transactions, and security filters—is transparent and interview-ready.

---

## Key Features

### Customer Experience
- **Dynamic Storefront (`home.jsp`)**: Interactive hero carousel, promotional banners, category strip, and 8 dynamic sections (*Featured Products, Today's Deals, Best Sellers, Trending Products, Electronics, Fashion, Home & Furniture, Recommended Products*).
- **Search, Filter & Sort (`products.jsp`)**: Keyword search across product names/descriptions/categories, category filtering, and sorting (Newest, Price Low→High, Price High→Low, Biggest Discount).
- **Product Details (`product-details.jsp`)**: Stock status, discount savings in INR (`₹`), quantity bounds validation, and similar products.
- **Shopping Cart (`cart.jsp`)**: Persistent MySQL-backed cart (`cart_items`), increment/decrement/remove/clear actions, MRP & savings breakdown, and stock limit validation.
- **Transactional Checkout (`checkout.jsp`)**: Saved/new delivery addresses, Cash on Delivery, backend total calculation, `SELECT ... FOR UPDATE` stock locking, automatic stock deduction, and atomic `commit()` / `rollback()`.
- **Order History & Profile (`orders.jsp`, `order-details.jsp`, `profile.jsp`)**: Row-level order ownership protection, profile updates, BCrypt password change, and address book management.

### Admin Panel (`/admin`)
- **Dashboard (`admin-dashboard.jsp`)**: Live KPIs (Total Products, Customers, Orders, Active Sales) and recent orders.
- **Product Management**: Full CRUD with support for **both** local multipart image upload (`/uploads`) and image URLs.
- **Category, Order & Customer Management**: Category CRUD with product dependency checks, order status updates (`PLACED` → `SHIPPED` → `DELIVERED` / `CANCELLED`), and customer directory inspection.

### Security
- BCrypt salted password hashing (`jBCrypt`).
- Session rotation on login and `no-cache` headers on protected views.
- `AuthenticationFilter` for customer routes and `AdminAuthorizationFilter` (`403 Forbidden`) for `/admin`.
- Dual client-side (JavaScript) and server-side (`ValidationUtil`) validation + `PreparedStatement` SQL injection protection.

---

## Technology Stack
| Layer | Technologies |
|---|---|
| **Frontend** | HTML5, CSS3, Vanilla JavaScript, JSP, JSTL 3.0, EL |
| **Backend** | Java 17, Jakarta Servlet API 6.0, JDBC, MVC, DAO Pattern |
| **Database** | MySQL 8.0 (`shopnow_db`), MySQL Connector/J 9.2.0 |
| **Security** | jBCrypt 0.4, Servlet Filters |
| **Server & Build** | Apache Tomcat 10.1, Apache Maven (`mvnw` / `mvnw.cmd`) |

---

## Project Architecture
```text
ShopNow/
├── src/main/java/com/shopnow/
│   ├── model/       # 7 JavaBeans (User, Address, Category, Product, CartItem, Order, OrderItem)
│   ├── dao/         # 6 JDBC DAOs (UserDAO, AddressDAO, CategoryDAO, ProductDAO, CartDAO, OrderDAO)
│   ├── util/        # DBConnection (env + properties), PasswordUtil, ValidationUtil
│   ├── servlet/     # 10 Servlets (Home, Product, Cart, Checkout, Order, Profile, Auth, Admin)
│   └── filter/      # AuthenticationFilter, AdminAuthorizationFilter
├── src/main/resources/
│   └── db.properties.example
├── src/main/webapp/
│   ├── css/style.css
│   ├── js/app.js
│   ├── images/products/  # Local product images + no-image.png fallback
│   ├── WEB-INF/
│   │   ├── web.xml
│   │   └── jspf/         # Shared header, footer, product-card, admin-nav fragments
│   └── *.jsp
├── database/
│   ├── schema.sql
│   └── sample-data.sql
├── documentation/        # Architecture, DB design, JDBC, flows & 45+ Interview Q&As
└── pom.xml
```

---

## Database Setup (`shopnow_db`)
1. Ensure **MySQL 8.0** is running.
2. Execute the schema and seed data scripts:
   ```sql
   SOURCE database/schema.sql;
   SOURCE database/sample-data.sql;
   ```
3. Configure database credentials using **either** method:
   - **Properties file (Local)**: Copy `src/main/resources/db.properties.example` to `src/main/resources/db.properties` and fill in your MySQL username and password.
   - **Environment variables (Recommended)**: Set `DB_URL`, `DB_USERNAME`, and `DB_PASSWORD`.

---

## How to Run Locally
1. **Prerequisites**: Java 17+ (JDK), MySQL 8.0, Apache Tomcat 10.1.
2. **Build the WAR** using Maven Wrapper:
   ```powershell
   .\mvnw.cmd clean package
   ```
   *(Or on Linux/macOS: `./mvnw clean package`)*
3. **Deploy to Apache Tomcat 10.1**:
   - Copy `target/ShopNow.war` into `<TOMCAT_HOME>/webapps/` (or run via Eclipse IDE Dynamic Web / Maven project on Tomcat 10.1).
   - Start Tomcat (`startup.bat` / `startup.sh`).
4. **Open in Browser**:
   - Storefront: `http://localhost:8080/ShopNow/`

### Demo Accounts (from `sample-data.sql`)
- **Customer**: `rahul@shopnow.com` / `Customer@123`
- **Admin**: `admin@shopnow.com` / `Admin@123`

---

## Screenshots
*(Add screenshots of your running storefront, cart, checkout, and admin dashboard here after capturing them locally.)*
- Homepage & Deals Carousel (`home.jsp`)
- Catalog Search & Filters (`products.jsp`)
- Shopping Cart & COD Checkout (`cart.jsp`, `checkout.jsp`)
- Admin Dashboard & Product Management (`admin-dashboard.jsp`, `manage-products.jsp`)

---

## Future Enhancements
- Online payment gateway integration (Razorpay / Stripe) alongside Cash on Delivery.
- Customer product reviews and star ratings.
- Pagination and wishlist support.
- Connection pooling (HikariCP / Tomcat JNDI `DataSource`) for production scaling.

---

## Interview Documentation
Detailed interview guides are included in [`documentation/`](documentation/):
- [`project-overview.md`](documentation/project-overview.md)
- [`database-design.md`](documentation/database-design.md)
- [`architecture.md`](documentation/architecture.md)
- [`jdbc-explanation.md`](documentation/jdbc-explanation.md)
- [`api-and-servlet-flow.md`](documentation/api-and-servlet-flow.md)
- [`explain-your-project.md`](documentation/explain-your-project.md)
- [`interview-questions.md`](documentation/interview-questions.md)
