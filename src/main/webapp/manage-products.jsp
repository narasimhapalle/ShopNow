<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Products - ShopNow Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <div style="display: flex; justify-content: space-between; align-items: center; gap: 12px; flex-wrap: wrap; margin-bottom: 16px;">
                <div>
                    <h1 style="color: var(--sn-navy);">Manage Products</h1>
                    <p style="color: var(--sn-muted); font-size: 0.9rem;">Add, update, price, restock, or remove products</p>
                </div>
                <a href="${pageContext.request.contextPath}/admin?action=addProduct" class="btn btn-primary">
                    + Add New Product
                </a>
            </div>

            <%@ include file="/WEB-INF/jspf/admin-nav.jspf" %>

            <c:if test="${param.success == 'created'}">
                <div class="alert alert-success">Product created successfully.</div>
            </c:if>
            <c:if test="${param.success == 'updated'}">
                <div class="alert alert-success">Product updated successfully.</div>
            </c:if>
            <c:if test="${param.success == 'deleted'}">
                <div class="alert alert-success">Product deleted successfully.</div>
            </c:if>
            <c:if test="${param.error == 'inuse'}">
                <div class="alert alert-danger">Cannot delete this product because it is referenced by existing customer orders.</div>
            </c:if>
            <c:if test="${param.error == 'notfound'}">
                <div class="alert alert-danger">Requested product was not found.</div>
            </c:if>

            <div class="surface-card">
                <div class="table-responsive">
                    <table class="sn-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Image</th>
                                <th>Product Name</th>
                                <th>Category</th>
                                <th>Price (&#8377;)</th>
                                <th>Discount</th>
                                <th>Stock</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="p" items="${products}">
                                <tr>
                                    <td>#<c:out value="${p.productId}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${p.externalImage}">
                                                <img src="<c:out value='${p.imageUrl}'/>" alt="" class="table-thumb"
                                                     onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                            </c:when>
                                            <c:otherwise>
                                                <img src="${pageContext.request.contextPath}/<c:out value='${empty p.imageUrl ? "images/no-image.png" : p.imageUrl}'/>"
                                                     alt="" class="table-thumb"
                                                     onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td><strong><c:out value="${p.productName}"/></strong></td>
                                    <td><c:out value="${p.categoryName}"/></td>
                                    <td>
                                        &#8377;<fmt:formatNumber value="${p.discountedPrice}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                    </td>
                                    <td><fmt:formatNumber value="${p.discount}" maxFractionDigits="0"/>%</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${p.stockQuantity > 0}">
                                                <span class="stock-pill stock-in"><c:out value="${p.stockQuantity}"/></span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="stock-pill stock-out">0</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div style="display: flex; gap: 6px;">
                                            <a href="${pageContext.request.contextPath}/admin?action=editProduct&id=${p.productId}"
                                               class="btn btn-outline btn-sm">Edit</a>
                                            <form action="${pageContext.request.contextPath}/admin" method="post"
                                                  class="confirm-delete-form"
                                                  data-confirm="Delete product '${p.productName}'?">
                                                <input type="hidden" name="action" value="deleteProduct">
                                                <input type="hidden" name="productId" value="${p.productId}">
                                                <button type="submit" class="btn btn-danger btn-sm">Delete</button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
