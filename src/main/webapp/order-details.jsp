<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order #SN-<c:out value="${order.orderId}"/> - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container" style="max-width: 980px;">
            <div class="breadcrumb">
                <a href="${pageContext.request.contextPath}/home">Home</a> &rsaquo;
                <a href="${pageContext.request.contextPath}/orders">My Orders</a> &rsaquo;
                <span>Order #SN-<c:out value="${order.orderId}"/></span>
            </div>

            <c:if test="${param.placed == 'true'}">
                <div class="alert alert-success">
                    <strong>Order Confirmed!</strong> Thank you for shopping with ShopNow. Your order
                    <strong>#SN-<c:out value="${order.orderId}"/></strong> has been placed successfully.
                </div>
            </c:if>

            <div class="surface-card" style="margin-bottom: 20px;">
                <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 18px; padding-bottom: 12px; border-bottom: 1px solid var(--sn-border);">
                    <div>
                        <h1 style="font-size: 1.4rem; color: var(--sn-navy);">Order #SN-<c:out value="${order.orderId}"/></h1>
                        <small style="color: var(--sn-muted);">
                            Placed on <fmt:formatDate value="${order.orderedAt}" pattern="dd MMM yyyy, hh:mm a"/>
                        </small>
                    </div>
                    <span class="status-badge status-${order.orderStatus}">
                        <c:out value="${order.orderStatus}"/>
                    </span>
                </div>

                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 18px;">
                    <div>
                        <h3 style="font-size: 0.95rem; color: var(--sn-navy); margin-bottom: 6px;">Shipping Address</h3>
                        <p style="font-size: 0.9rem; color: var(--sn-text);">
                            <strong><c:out value="${order.customerName}"/></strong><br>
                            <c:out value="${order.shippingAddress}"/><br>
                            Phone: <c:out value="${order.customerPhone}"/>
                        </p>
                    </div>
                    <div>
                        <h3 style="font-size: 0.95rem; color: var(--sn-navy); margin-bottom: 6px;">Payment Information</h3>
                        <p style="font-size: 0.9rem; color: var(--sn-text);">
                            Method: <strong><c:out value="${order.paymentMethod}"/></strong><br>
                            Status: <strong><c:out value="${order.paymentStatus}"/></strong><br>
                            Grand Total:
                            <strong>
                                &#8377;<fmt:formatNumber value="${order.totalAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                            </strong>
                        </p>
                    </div>
                </div>
            </div>

            <div class="surface-card">
                <h2 style="font-size: 1.15rem; color: var(--sn-navy); margin-bottom: 14px;">Purchased Items</h2>
                <div class="table-responsive">
                    <table class="sn-table">
                        <thead>
                            <tr>
                                <th>Product</th>
                                <th>Unit Price</th>
                                <th>Quantity</th>
                                <th>Line Total</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="item" items="${order.items}">
                                <tr>
                                    <td>
                                        <div style="display: flex; align-items: center; gap: 12px;">
                                            <c:choose>
                                                <c:when test="${item.externalImage}">
                                                    <img src="<c:out value='${item.imageUrl}'/>" alt="" class="table-thumb"
                                                         onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                                </c:when>
                                                <c:otherwise>
                                                    <img src="${pageContext.request.contextPath}/<c:out value='${empty item.imageUrl ? "images/no-image.png" : item.imageUrl}'/>"
                                                         alt="" class="table-thumb"
                                                         onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                                </c:otherwise>
                                            </c:choose>
                                            <a href="${pageContext.request.contextPath}/product?id=${item.productId}"
                                               style="font-weight: 600; color: var(--sn-navy);">
                                                <c:out value="${item.productName}"/>
                                            </a>
                                        </div>
                                    </td>
                                    <td>&#8377;<fmt:formatNumber value="${item.purchasePrice}" type="number" minFractionDigits="2" maxFractionDigits="2"/></td>
                                    <td><c:out value="${item.quantity}"/></td>
                                    <td><strong>&#8377;<fmt:formatNumber value="${item.lineTotal}" type="number" minFractionDigits="2" maxFractionDigits="2"/></strong></td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>

                <div style="margin-top: 18px; display: flex; justify-content: space-between; flex-wrap: wrap; gap: 10px;">
                    <a href="${pageContext.request.contextPath}/orders" class="btn btn-outline">&larr; Back to My Orders</a>
                    <a href="${pageContext.request.contextPath}/products" class="btn btn-primary">Continue Shopping</a>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
