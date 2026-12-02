package com.shopnow.servlet;

import com.shopnow.dao.CategoryDAO;
import com.shopnow.dao.ProductDAO;
import com.shopnow.model.Category;
import com.shopnow.model.Product;
import com.shopnow.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

/**
 * Handles product catalog browsing, search, category filtering, sorting, and single product details.
 */
@WebServlet(urlPatterns = {"/products", "/product"})
public class ProductServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        try {
            if ("/product".equals(path)) {
                handleProductDetails(req, resp);
            } else {
                handleProductList(req, resp);
            }
        } catch (SQLException e) {
            throw new ServletException("Failed to fetch product data from database.", e);
        }
    }

    private void handleProductList(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        String keyword = ValidationUtil.trim(req.getParameter("q"));
        Integer categoryId = ValidationUtil.parsePositiveInt(req.getParameter("categoryId"));
        String sort = ValidationUtil.trim(req.getParameter("sort"));

        List<Category> categories = categoryDAO.findAll();
        List<Product> products = productDAO.searchAndFilter(keyword, categoryId, sort);

        Category selectedCategory = null;
        if (categoryId != null) {
            for (Category c : categories) {
                if (c.getCategoryId() == categoryId) {
                    selectedCategory = c;
                    break;
                }
            }
        }

        req.setAttribute("categories", categories);
        req.setAttribute("products", products);
        req.setAttribute("keyword", keyword);
        req.setAttribute("selectedCategoryId", categoryId);
        req.setAttribute("selectedCategory", selectedCategory);
        req.setAttribute("sort", sort);

        req.getRequestDispatcher("/products.jsp").forward(req, resp);
    }

    private void handleProductDetails(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        Integer productId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
        if (productId == null) {
            resp.sendRedirect(req.getContextPath() + "/products");
            return;
        }

        Product product = productDAO.findById(productId);
        if (product == null) {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            req.setAttribute("errorMessage", "The requested product was not found.");
            req.getRequestDispatcher("/error.jsp").forward(req, resp);
            return;
        }

        List<Product> related = productDAO.searchAndFilter(null, product.getCategoryId(), "newest");
        related.removeIf(p -> p.getProductId() == product.getProductId());
        if (related.size() > 4) {
            related = related.subList(0, 4);
        }

        req.setAttribute("product", product);
        req.setAttribute("relatedProducts", related);
        req.getRequestDispatcher("/product-details.jsp").forward(req, resp);
    }
}
