package com.shopnow.servlet;

import com.shopnow.dao.AddressDAO;
import com.shopnow.dao.CategoryDAO;
import com.shopnow.dao.OrderDAO;
import com.shopnow.dao.ProductDAO;
import com.shopnow.dao.UserDAO;
import com.shopnow.model.Category;
import com.shopnow.model.Order;
import com.shopnow.model.Product;
import com.shopnow.model.User;
import com.shopnow.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.sql.SQLException;
import java.util.Set;
import java.util.UUID;

/**
 * Central Admin controller for dashboard statistics, product CRUD, category CRUD,
 * customer directory, and order management. Protected by AdminAuthorizationFilter.
 */
@WebServlet("/admin")
@MultipartConfig(
        fileSizeThreshold = 512 * 1024,
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 10 * 1024 * 1024
)
public class AdminServlet extends HttpServlet {

    private static final Set<String> ALLOWED_EXTENSIONS = Set.of(".jpg", ".jpeg", ".png", ".webp", ".gif");
    private static final Set<String> ALLOWED_ORDER_STATUSES = Set.of("PLACED", "SHIPPED", "DELIVERED", "CANCELLED");

    private final ProductDAO productDAO = new ProductDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final UserDAO userDAO = new UserDAO();
    private final AddressDAO addressDAO = new AddressDAO();
    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trim(req.getParameter("action"));
        try {
            switch (action) {
                case "products":
                    req.setAttribute("products", productDAO.findAll());
                    req.getRequestDispatcher("/manage-products.jsp").forward(req, resp);
                    break;
                case "addProduct":
                    req.setAttribute("categories", categoryDAO.findAll());
                    req.getRequestDispatcher("/add-product.jsp").forward(req, resp);
                    break;
                case "editProduct":
                    showEditProduct(req, resp);
                    break;
                case "categories":
                    req.setAttribute("categories", categoryDAO.findAll());
                    req.getRequestDispatcher("/manage-categories.jsp").forward(req, resp);
                    break;
                case "orders":
                    req.setAttribute("orders", orderDAO.findAllOrders());
                    req.getRequestDispatcher("/manage-orders.jsp").forward(req, resp);
                    break;
                case "orderDetails":
                    showOrderDetails(req, resp);
                    break;
                case "customers":
                    showCustomers(req, resp);
                    break;
                default:
                    showDashboard(req, resp);
                    break;
            }
        } catch (SQLException e) {
            throw new ServletException("Admin operation failed due to a database error.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trim(req.getParameter("action"));
        try {
            switch (action) {
                case "createProduct":
                    handleCreateProduct(req, resp);
                    break;
                case "updateProduct":
                    handleUpdateProduct(req, resp);
                    break;
                case "deleteProduct":
                    handleDeleteProduct(req, resp);
                    break;
                case "createCategory":
                    handleCreateCategory(req, resp);
                    break;
                case "updateCategory":
                    handleUpdateCategory(req, resp);
                    break;
                case "deleteCategory":
                    handleDeleteCategory(req, resp);
                    break;
                case "updateOrderStatus":
                    handleUpdateOrderStatus(req, resp);
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/admin");
                    break;
            }
        } catch (SQLException e) {
            throw new ServletException("Admin update failed due to a database error.", e);
        }
    }

    private void showDashboard(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        req.setAttribute("totalProducts", productDAO.countProducts());
        req.setAttribute("totalCustomers", userDAO.countCustomers());
        req.setAttribute("totalOrders", orderDAO.countOrders());
        req.setAttribute("totalSales", orderDAO.getTotalSales());
        req.setAttribute("recentOrders", orderDAO.findRecentOrders(8));
        req.getRequestDispatcher("/admin-dashboard.jsp").forward(req, resp);
    }

    private void showEditProduct(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        Integer productId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
        if (productId == null) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=products");
            return;
        }
        Product product = productDAO.findById(productId);
        if (product == null) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=products&error=notfound");
            return;
        }
        req.setAttribute("product", product);
        req.setAttribute("categories", categoryDAO.findAll());
        req.getRequestDispatcher("/edit-product.jsp").forward(req, resp);
    }

    private void showOrderDetails(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        Integer orderId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
        if (orderId != null) {
            Order selectedOrder = orderDAO.findByIdForAdmin(orderId);
            req.setAttribute("selectedOrder", selectedOrder);
        }
        req.setAttribute("orders", orderDAO.findAllOrders());
        req.getRequestDispatcher("/manage-orders.jsp").forward(req, resp);
    }

    private void showCustomers(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        req.setAttribute("customers", userDAO.findAllCustomers());
        Integer customerId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
        if (customerId != null) {
            User selectedCustomer = userDAO.findById(customerId);
            if (selectedCustomer != null) {
                selectedCustomer.setPassword(null);
                req.setAttribute("selectedCustomer", selectedCustomer);
                req.setAttribute("customerAddresses", addressDAO.findByUserId(customerId));
                req.setAttribute("customerOrders", orderDAO.findByUserId(customerId));
            }
        }
        req.getRequestDispatcher("/manage-customers.jsp").forward(req, resp);
    }

    private void handleCreateProduct(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        Product product = new Product();
        String error = populateAndValidateProduct(req, product, false);
        if (error != null) {
            req.setAttribute("error", error);
            req.setAttribute("product", product);
            req.setAttribute("categories", categoryDAO.findAll());
            req.getRequestDispatcher("/add-product.jsp").forward(req, resp);
            return;
        }

        productDAO.createProduct(product);
        resp.sendRedirect(req.getContextPath() + "/admin?action=products&success=created");
    }

    private void handleUpdateProduct(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        Integer productId = ValidationUtil.parsePositiveInt(req.getParameter("productId"));
        if (productId == null) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=products");
            return;
        }

        Product existing = productDAO.findById(productId);
        if (existing == null) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=products&error=notfound");
            return;
        }

        Product product = new Product();
        product.setProductId(productId);
        product.setImageUrl(existing.getImageUrl());
        String error = populateAndValidateProduct(req, product, true);
        if (error != null) {
            req.setAttribute("error", error);
            req.setAttribute("product", product);
            req.setAttribute("categories", categoryDAO.findAll());
            req.getRequestDispatcher("/edit-product.jsp").forward(req, resp);
            return;
        }

        productDAO.updateProduct(product);
        resp.sendRedirect(req.getContextPath() + "/admin?action=products&success=updated");
    }

    private void handleDeleteProduct(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, IOException {
        Integer productId = ValidationUtil.parsePositiveInt(req.getParameter("productId"));
        if (productId == null) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=products");
            return;
        }
        try {
            productDAO.deleteProduct(productId);
            resp.sendRedirect(req.getContextPath() + "/admin?action=products&success=deleted");
        } catch (SQLException e) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=products&error=inuse");
        }
    }

    private void handleCreateCategory(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, IOException {
        String name = ValidationUtil.trim(req.getParameter("categoryName"));
        String description = ValidationUtil.trim(req.getParameter("description"));

        if (ValidationUtil.isBlank(name) || name.length() > 100) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=categories&error=invalid");
            return;
        }
        if (categoryDAO.categoryNameExists(name, null)) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=categories&error=duplicate");
            return;
        }

        Category cat = new Category(0, name, description);
        categoryDAO.createCategory(cat);
        resp.sendRedirect(req.getContextPath() + "/admin?action=categories&success=created");
    }

    private void handleUpdateCategory(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, IOException {
        Integer categoryId = ValidationUtil.parsePositiveInt(req.getParameter("categoryId"));
        String name = ValidationUtil.trim(req.getParameter("categoryName"));
        String description = ValidationUtil.trim(req.getParameter("description"));

        if (categoryId == null || ValidationUtil.isBlank(name) || name.length() > 100) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=categories&error=invalid");
            return;
        }
        if (categoryDAO.categoryNameExists(name, categoryId)) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=categories&error=duplicate");
            return;
        }

        categoryDAO.updateCategory(new Category(categoryId, name, description));
        resp.sendRedirect(req.getContextPath() + "/admin?action=categories&success=updated");
    }

    private void handleDeleteCategory(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, IOException {
        Integer categoryId = ValidationUtil.parsePositiveInt(req.getParameter("categoryId"));
        if (categoryId == null) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=categories");
            return;
        }
        if (categoryDAO.hasProducts(categoryId)) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=categories&error=hasProducts");
            return;
        }
        categoryDAO.deleteCategory(categoryId);
        resp.sendRedirect(req.getContextPath() + "/admin?action=categories&success=deleted");
    }

    private void handleUpdateOrderStatus(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, IOException {
        Integer orderId = ValidationUtil.parsePositiveInt(req.getParameter("orderId"));
        String newStatus = ValidationUtil.trim(req.getParameter("orderStatus")).toUpperCase();

        if (orderId == null || !ALLOWED_ORDER_STATUSES.contains(newStatus)) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=orders&error=invalidStatus");
            return;
        }

        Order existing = orderDAO.findByIdForAdmin(orderId);
        if (existing == null) {
            resp.sendRedirect(req.getContextPath() + "/admin?action=orders&error=notfound");
            return;
        }

        String paymentStatus = existing.getPaymentStatus();
        if ("DELIVERED".equals(newStatus)) {
            paymentStatus = "PAID";
        } else if ("CANCELLED".equals(newStatus) && !"PAID".equals(paymentStatus)) {
            paymentStatus = "CANCELLED";
        }

        orderDAO.updateOrderStatus(orderId, newStatus, paymentStatus);
        resp.sendRedirect(req.getContextPath() + "/admin?action=orders&success=statusUpdated");
    }

    private String populateAndValidateProduct(HttpServletRequest req, Product product, boolean isUpdate)
            throws IOException, ServletException {
        String name = ValidationUtil.trim(req.getParameter("productName"));
        String description = ValidationUtil.trim(req.getParameter("description"));
        Integer categoryId = ValidationUtil.parsePositiveInt(req.getParameter("categoryId"));
        BigDecimal price = ValidationUtil.parseNonNegativeDecimal(req.getParameter("price"));
        BigDecimal discount = ValidationUtil.parseNonNegativeDecimal(req.getParameter("discount"));
        Integer stock = ValidationUtil.parseNonNegativeInt(req.getParameter("stockQuantity"));
        String imageUrlInput = ValidationUtil.trim(req.getParameter("imageUrl"));

        product.setProductName(name);
        product.setDescription(description);
        product.setCategoryId(categoryId != null ? categoryId : 0);
        product.setPrice(price);
        product.setDiscount(discount != null ? discount : BigDecimal.ZERO);
        product.setStockQuantity(stock != null ? stock : 0);

        if (ValidationUtil.isBlank(name) || name.length() > 200) {
            return "Product name is required (max 200 characters).";
        }
        if (categoryId == null) {
            return "Please select a valid category.";
        }
        if (price == null || price.compareTo(BigDecimal.ZERO) <= 0) {
            return "Price must be greater than 0.";
        }
        if (product.getDiscount().compareTo(new BigDecimal("95")) > 0) {
            return "Discount must be between 0% and 95%.";
        }
        if (stock == null) {
            return "Stock quantity must be 0 or greater.";
        }

        Part filePart = null;
        try {
            filePart = req.getPart("imageFile");
        } catch (IllegalStateException e) {
            return "Uploaded image exceeds maximum size of 5 MB.";
        }

        if (filePart != null && filePart.getSize() > 0) {
            String submittedName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            String ext = "";
            int dotIdx = submittedName.lastIndexOf('.');
            if (dotIdx >= 0) {
                ext = submittedName.substring(dotIdx).toLowerCase();
            }
            if (!ALLOWED_EXTENSIONS.contains(ext)) {
                return "Unsupported image format. Allowed formats: .jpg, .jpeg, .png, .webp, .gif";
            }

            String realUploadsDir = getServletContext().getRealPath("/uploads");
            if (realUploadsDir == null) {
                return "Server upload path is unavailable.";
            }
            Path uploadPath = Paths.get(realUploadsDir);
            Files.createDirectories(uploadPath);

            String savedFileName = "prod-" + UUID.randomUUID().toString().substring(0, 8) + ext;
            try (InputStream in = filePart.getInputStream()) {
                Files.copy(in, uploadPath.resolve(savedFileName), StandardCopyOption.REPLACE_EXISTING);
            }
            product.setImageUrl("uploads/" + savedFileName);
        } else if (!ValidationUtil.isBlank(imageUrlInput)) {
            product.setImageUrl(imageUrlInput);
        } else if (!isUpdate || ValidationUtil.isBlank(product.getImageUrl())) {
            product.setImageUrl("images/no-image.png");
        }

        return null;
    }
}
