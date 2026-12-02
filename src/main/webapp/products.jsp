<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Shop Products - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <div class="breadcrumb">
                <a href="${pageContext.request.contextPath}/home">Home</a> &rsaquo;
                <span>Products</span>
                <c:if test="${not empty selectedCategory}">
                    &rsaquo; <span><c:out value="${selectedCategory.categoryName}"/></span>
                </c:if>
            </div>

            <div class="catalog-layout">
                <!-- Category Filter Sidebar -->
                <aside class="filter-sidebar">
                    <h3>Categories</h3>
                    <ul class="filter-list">
                        <li>
                            <a href="${pageContext.request.contextPath}/products?q=${keyword}&sort=${sort}"
                               class="${empty selectedCategoryId ? 'active' : ''}">
                                All Categories
                            </a>
                        </li>
                        <c:forEach var="cat" items="${categories}">
                            <li>
                                <a href="${pageContext.request.contextPath}/products?categoryId=${cat.categoryId}&q=${keyword}&sort=${sort}"
                                   class="${selectedCategoryId == cat.categoryId ? 'active' : ''}">
                                    <c:out value="${cat.categoryName}"/>
                                </a>
                            </li>
                        </c:forEach>
                    </ul>
                </aside>

                <!-- Product Results -->
                <div>
                    <div class="catalog-toolbar">
                        <div>
                            <strong><c:out value="${products.size()}"/></strong> products found
                            <c:if test="${not empty keyword}">
                                for &ldquo;<c:out value="${keyword}"/>&rdquo;
                            </c:if>
                            <c:if test="${not empty selectedCategory}">
                                in <strong><c:out value="${selectedCategory.categoryName}"/></strong>
                            </c:if>
                        </div>

                        <form action="${pageContext.request.contextPath}/products" method="get" style="display: flex; align-items: center; gap: 8px;">
                            <c:if test="${not empty keyword}">
                                <input type="hidden" name="q" value="<c:out value='${keyword}'/>">
                            </c:if>
                            <c:if test="${not empty selectedCategoryId}">
                                <input type="hidden" name="categoryId" value="${selectedCategoryId}">
                            </c:if>
                            <label for="sortSelect" style="font-size: 0.88rem; color: var(--sn-muted);">Sort by:</label>
                            <select id="sortSelect" name="sort" class="form-control" style="width: auto; padding: 6px 10px;"
                                    onchange="this.form.submit()">
                                <option value="newest" ${sort == 'newest' or empty sort ? 'selected' : ''}>Newest First</option>
                                <option value="price_asc" ${sort == 'price_asc' ? 'selected' : ''}>Price: Low to High</option>
                                <option value="price_desc" ${sort == 'price_desc' ? 'selected' : ''}>Price: High to Low</option>
                                <option value="discount" ${sort == 'discount' ? 'selected' : ''}>Biggest Discount</option>
                            </select>
                        </form>
                    </div>

                    <c:choose>
                        <c:when test="${empty products}">
                            <div class="surface-card" style="text-align: center; padding: 48px 24px;">
                                <h2 style="margin-bottom: 8px; color: var(--sn-navy);">No products matched your filter</h2>
                                <p style="color: var(--sn-muted); margin-bottom: 18px;">
                                    Try clearing your search term or choosing another category.
                                </p>
                                <a href="${pageContext.request.contextPath}/products" class="btn btn-primary">
                                    View All Products
                                </a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="product-grid">
                                <c:forEach var="p" items="${products}">
                                    <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
