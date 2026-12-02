# ShopNow – Project Overview

## 1. Project Introduction
**ShopNow** (*"Everything You Love, One Click Away."*) is a complete full-stack e-commerce web application built using traditional Java web technologies (**Jakarta Servlets, JSP, JSTL, Core Java 17, JDBC, and MySQL 8.0**) deployed on **Apache Tomcat 10.1**.

The application supports two distinct user roles:
- **Customer**: Browse 8 dynamic storefront sections, search and filter products by category and price, manage a persistent shopping cart with live stock validation, place Cash on Delivery orders using atomic JDBC transactions, view order history, and manage profile/delivery addresses.
- **Administrator**: Access a role-protected Admin Dashboard displaying live KPIs (total products, registered customers, total orders, active sales), manage products (including both local image upload and image URL), manage categories, inspect registered customers, and update order fulfillment statuses.

---

## 2. Project Objective
1. Build a production-style e-commerce platform using clean **MVC + DAO** architecture without hiding fundamentals behind heavy frameworks like Spring Boot or Hibernate.
2. Demonstrate mastery of **HTTP request/response lifecycle**, **HttpSession management**, **Servlet Filters**, **JDBC PreparedStatements**, **SQL JOINs**, **JDBC transactions (`commit`/`rollback`)**, **BCrypt password hashing**, and **server + client validation**.
3. Serve as a thorough, real-code reference for Java Full-Stack Developer technical interviews.

---

## 3. Why This Technology Stack Was Selected
| Layer | Technology | Why Chosen |
|---|---|---|
| **Language** | Java 17 | Long-Term Support (LTS), strong type safety, modern collections & `try-with-resources`. |
| **Web Container** | Apache Tomcat 10.1 | Industry-standard Servlet/JSP container supporting Jakarta EE 10 (`jakarta.servlet.*`). |
| **Controller** | Jakarta Servlets (`@WebServlet`, `@WebFilter`) | Gives complete control over HTTP `doGet()`/`doPost()`, redirects (PRG pattern), sessions, and multipart file uploads. |
| **View** | JSP + JSTL 3.0 + EL | Clean separation of HTML presentation from Java business logic without scriptlets (`<% %>`). |
| **Frontend** | HTML5, CSS3, Vanilla JS | Responsive grid/flexbox design, smooth hover/carousel interactions, and instant client-side validation without framework overhead. |
| **Data Access** | JDBC + DAO Pattern | Direct understanding of SQL queries, `PreparedStatement`, `ResultSet` mapping, and manual transaction control. |
| **Database** | MySQL 8.0 (`shopnow_db`) | Reliable ACID-compliant RDBMS supporting InnoDB row-level locking (`FOR UPDATE`) and foreign key constraints. |
| **Security** | jBCrypt (`org.mindrot:jbcrypt`) | Adaptive salted password hashing; plain-text passwords are never stored. |
| **Build Tool** | Apache Maven (`pom.xml` + `mvnw`) | Standardized WAR packaging and dependency management compatible with Eclipse IDE and CLI. |
