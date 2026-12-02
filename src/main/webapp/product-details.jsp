<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${product.productName}"/> - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <div class="breadcrumb">
                <a href="${pageContext.request.contextPath}/home">Home</a> &rsaquo;
                <a href="${pageContext.request.contextPath}/products?categoryId=${product.categoryId}">
                    <c:out value="${product.categoryName}"/>
                </a> &rsaquo;
                <span><c:out value="${product.productName}"/></span>
            </div>

            <c:if test="${not empty param.error}">
                <div class="alert alert-danger"><c:out value="${param.error}"/></div>
            </c:if>

            <div class="details-card">
                <div class="details-image-box">
                    <c:choose>
                        <c:when test="${product.externalImage}">
                            <img src="<c:out value='${product.imageUrl}'/>"
                                 alt="<c:out value='${product.productName}'/>"
                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                        </c:when>
                        <c:otherwise>
                            <img src="${pageContext.request.contextPath}/<c:out value='${empty product.imageUrl ? "images/no-image.png" : product.imageUrl}'/>"
                                 alt="<c:out value='${product.productName}'/>"
                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                        </c:otherwise>
                    </c:choose>
                </div>

                <div>
                    <div class="product-category-tag"><c:out value="${product.categoryName}"/></div>
                    <h1 class="details-title"><c:out value="${product.productName}"/></h1>

                    <div class="details-price-box">
                        <div class="product-price-row">
                            <span class="details-selling-price">
                                &#8377;<fmt:formatNumber value="${product.discountedPrice}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                            </span>
                            <c:if test="${product.discount > 0}">
                                <span class="product-mrp" style="font-size: 1rem;">
                                    &#8377;<fmt:formatNumber value="${product.price}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                </span>
                                <span class="product-save" style="font-size: 0.92rem;">
                                    Save <fmt:formatNumber value="${product.discount}" maxFractionDigits="0"/>%
                                </span>
                            </c:if>
                        </div>
                        <small style="color: var(--sn-muted);">Inclusive of all taxes</small>
                    </div>

                    <div style="margin-bottom: 14px;">
                        <c:choose>
                            <c:when test="${product.stockQuantity > 10}">
                                <span class="stock-pill stock-in">In Stock (<c:out value="${product.stockQuantity}"/> available)</span>
                            </c:when>
                            <c:when test="${product.stockQuantity > 0}">
                                <span class="stock-pill stock-low">Hurry! Only <c:out value="${product.stockQuantity}"/> left</span>
                            </c:when>
                            <c:otherwise>
                                <span class="stock-pill stock-out">Currently Out of Stock</span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <p class="details-description"><c:out value="${product.description}"/></p>

                    <form action="${pageContext.request.contextPath}/cart" method="post">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="productId" value="${product.productId}">

                        <div class="qty-control-row">
                            <label for="detailQty" class="form-label" style="margin-bottom: 0;">Quantity:</label>
                            <input type="number" id="detailQty" name="quantity" value="1"
                                   min="1" max="${product.stockQuantity > 0 ? product.stockQuantity : 1}"
                                   class="qty-input"
                                   onchange="validateQuantityInput(this, ${product.stockQuantity})"
                                   <c:if test="${!product.inStock}">disabled</c:if>>
                        </div>

                        <div style="display: flex; gap: 12px; flex-wrap: wrap;">
                            <button type="submit" class="btn btn-primary" style="min-width: 200px;"
                                    <c:if test="${!product.inStock}">disabled</c:if>>
                                <c:choose>
                                    <c:when test="${product.inStock}">&#128722; Add to Cart</c:when>
                                    <c:otherwise>Out of Stock</c:otherwise>
                                </c:choose>
                            </button>
                            <a href="${pageContext.request.contextPath}/products?categoryId=${product.categoryId}"
                               class="btn btn-outline">
                                More in <c:out value="${product.categoryName}"/>
                            </a>
                        </div>
                    </form>

                    <div class="trust-badges">
                        <div>&#128666; Cash on Delivery Eligible</div>
                        <div>&#128274; Verified Seller &amp; Quality</div>
                        <div>&#8617;&#65039; 7-Day Easy Replacement</div>
                    </div>
                </div>
            </div>

            <c:if test="${not empty relatedProducts}">
                <section class="sn-section">
                    <div class="sn-section-header">
                        <h2 class="sn-section-title">Similar Products</h2>
                    </div>
                    <div class="product-grid">
                        <c:forEach var="p" items="${relatedProducts}">
                            <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                        </c:forEach>
                    </div>
                </section>
            </c:if>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
