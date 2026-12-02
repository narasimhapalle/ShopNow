package com.shopnow.servlet;

import com.shopnow.dao.CategoryDAO;
import com.shopnow.dao.ProductDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Loads categories and all 8 storefront product sections from MySQL for home.jsp.
 */
@WebServlet("/home")
public class HomeServlet extends HttpServlet {

    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final ProductDAO productDAO = new ProductDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("categories", categoryDAO.findAll());
            req.setAttribute("featuredProducts", productDAO.findFeatured(4));
            req.setAttribute("bestSellers", productDAO.findBestSellers(4));
            req.setAttribute("trendingProducts", productDAO.findTrending(4));
            req.setAttribute("todaysDeals", productDAO.findTodaysDeals(4));
            req.setAttribute("electronicsProducts", productDAO.findByCategoryName("Electronics", 4));
            req.setAttribute("fashionProducts", productDAO.findByCategoryName("Fashion", 4));
            req.setAttribute("homeFurnitureProducts", productDAO.findByCategoryName("Home and Furniture", 4));
            req.setAttribute("recommendedProducts", productDAO.findRecommended(4));

            req.getRequestDispatcher("/home.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Unable to load homepage products from database.", e);
        }
    }
}
