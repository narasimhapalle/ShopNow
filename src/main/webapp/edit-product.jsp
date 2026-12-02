<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Product - ShopNow Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container" style="max-width: 760px;">
            <%@ include file="/WEB-INF/jspf/admin-nav.jspf" %>

            <div class="surface-card">
                <h1 style="margin-bottom: 16px; color: var(--sn-navy);">
                    Edit Product #<c:out value="${product.productId}"/>
                </h1>

                <c:if test="${not empty requestScope.error}">
                    <div class="alert alert-danger"><c:out value="${requestScope.error}"/></div>
                </c:if>

                <form id="productForm" action="${pageContext.request.contextPath}/admin" method="post"
                      enctype="multipart/form-data">
                    <input type="hidden" name="action" value="updateProduct">
                    <input type="hidden" name="productId" value="${product.productId}">

                    <%@ include file="/WEB-INF/jspf/product-form-fields.jspf" %>

                    <div style="display: flex; gap: 10px;">
                        <button type="submit" class="btn btn-primary">Update Product</button>
                        <a href="${pageContext.request.contextPath}/admin?action=products" class="btn btn-outline">Cancel</a>
                    </div>
                </form>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
