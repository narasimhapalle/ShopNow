<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Orders - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <h1 style="color: var(--sn-navy); margin-bottom: 16px;">My Orders</h1>

            <c:choose>
                <c:when test="${empty orders}">
                    <div class="surface-card" style="text-align: center; padding: 48px 24px;">
                        <h2 style="color: var(--sn-navy); margin-bottom: 8px;">No orders placed yet</h2>
                        <p style="color: var(--sn-muted); margin-bottom: 18px;">
                            Explore our catalog and place your first Cash on Delivery order!
                        </p>
                        <a href="${pageContext.request.contextPath}/products" class="btn btn-primary">Start Shopping</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="surface-card">
                        <div class="table-responsive">
                            <table class="sn-table">
                                <thead>
                                    <tr>
                                        <th>Order ID</th>
                                        <th>Ordered On</th>
                                        <th>Delivery Address</th>
                                        <th>Total (&#8377;)</th>
                                        <th>Payment</th>
                                        <th>Order Status</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="o" items="${orders}">
                                        <tr>
                                            <td><strong>#SN-<c:out value="${o.orderId}"/></strong></td>
                                            <td><fmt:formatDate value="${o.orderedAt}" pattern="dd MMM yyyy, hh:mm a"/></td>
                                            <td style="max-width: 300px;"><c:out value="${o.shippingAddress}"/></td>
                                            <td>
                                                <strong>
                                                    &#8377;<fmt:formatNumber value="${o.totalAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                </strong>
                                            </td>
                                            <td>
                                                <c:out value="${o.paymentMethod}"/>
                                                (<c:out value="${o.paymentStatus}"/>)
                                            </td>
                                            <td>
                                                <span class="status-badge status-${o.orderStatus}">
                                                    <c:out value="${o.orderStatus}"/>
                                                </span>
                                            </td>
                                            <td>
                                                <a href="${pageContext.request.contextPath}/order-details?id=${o.orderId}"
                                                   class="btn btn-outline btn-sm">View Details</a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
