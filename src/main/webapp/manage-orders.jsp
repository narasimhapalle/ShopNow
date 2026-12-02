<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Orders - ShopNow Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <h1 style="color: var(--sn-navy); margin-bottom: 16px;">Manage Orders</h1>
            <%@ include file="/WEB-INF/jspf/admin-nav.jspf" %>

            <c:if test="${param.success == 'statusUpdated'}">
                <div class="alert alert-success">Order status updated successfully.</div>
            </c:if>
            <c:if test="${not empty param.error}">
                <div class="alert alert-danger">Unable to update order status. Please verify the selected status.</div>
            </c:if>

            <!-- Selected Order Details Inspection -->
            <c:if test="${not empty selectedOrder}">
                <div class="surface-card" style="margin-bottom: 22px; border-left: 4px solid var(--sn-primary);">
                    <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; margin-bottom: 14px;">
                        <h2 style="font-size: 1.18rem; color: var(--sn-navy);">
                            Order #SN-<c:out value="${selectedOrder.orderId}"/> Details
                        </h2>
                        <span class="status-badge status-${selectedOrder.orderStatus}">
                            <c:out value="${selectedOrder.orderStatus}"/>
                        </span>
                    </div>

                    <p style="font-size: 0.9rem; margin-bottom: 12px;">
                        <strong>Customer:</strong> <c:out value="${selectedOrder.customerName}"/>
                        (<c:out value="${selectedOrder.customerEmail}"/>, <c:out value="${selectedOrder.customerPhone}"/>)<br>
                        <strong>Shipping Address:</strong> <c:out value="${selectedOrder.shippingAddress}"/><br>
                        <strong>Payment:</strong> <c:out value="${selectedOrder.paymentMethod}"/> (<c:out value="${selectedOrder.paymentStatus}"/>)
                    </p>

                    <div class="table-responsive">
                        <table class="sn-table">
                            <thead>
                                <tr>
                                    <th>Product</th>
                                    <th>Purchase Price</th>
                                    <th>Qty</th>
                                    <th>Line Total</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="item" items="${selectedOrder.items}">
                                    <tr>
                                        <td><c:out value="${item.productName}"/></td>
                                        <td>&#8377;<fmt:formatNumber value="${item.purchasePrice}" type="number" minFractionDigits="2" maxFractionDigits="2"/></td>
                                        <td><c:out value="${item.quantity}"/></td>
                                        <td><strong>&#8377;<fmt:formatNumber value="${item.lineTotal}" type="number" minFractionDigits="2" maxFractionDigits="2"/></strong></td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </c:if>

            <!-- All Orders Table -->
            <div class="surface-card">
                <div class="table-responsive">
                    <table class="sn-table">
                        <thead>
                            <tr>
                                <th>Order ID</th>
                                <th>Customer</th>
                                <th>Ordered On</th>
                                <th>Amount (&#8377;)</th>
                                <th>Payment</th>
                                <th>Status</th>
                                <th>Update Status</th>
                                <th>Items</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="o" items="${orders}">
                                <tr>
                                    <td><strong>#SN-<c:out value="${o.orderId}"/></strong></td>
                                    <td>
                                        <c:out value="${o.customerName}"/><br>
                                        <small style="color: var(--sn-muted);"><c:out value="${o.customerEmail}"/></small>
                                    </td>
                                    <td><fmt:formatDate value="${o.orderedAt}" pattern="dd MMM yyyy, hh:mm a"/></td>
                                    <td><strong>&#8377;<fmt:formatNumber value="${o.totalAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/></strong></td>
                                    <td>
                                        <c:out value="${o.paymentMethod}"/><br>
                                        <small style="color: var(--sn-muted);"><c:out value="${o.paymentStatus}"/></small>
                                    </td>
                                    <td>
                                        <span class="status-badge status-${o.orderStatus}">
                                            <c:out value="${o.orderStatus}"/>
                                        </span>
                                    </td>
                                    <td>
                                        <form action="${pageContext.request.contextPath}/admin" method="post"
                                              style="display: flex; gap: 6px; align-items: center;">
                                            <input type="hidden" name="action" value="updateOrderStatus">
                                            <input type="hidden" name="orderId" value="${o.orderId}">
                                            <select name="orderStatus" class="form-control" style="width: auto; padding: 5px 8px; font-size: 0.84rem;">
                                                <option value="PLACED" ${o.orderStatus == 'PLACED' ? 'selected' : ''}>PLACED</option>
                                                <option value="SHIPPED" ${o.orderStatus == 'SHIPPED' ? 'selected' : ''}>SHIPPED</option>
                                                <option value="DELIVERED" ${o.orderStatus == 'DELIVERED' ? 'selected' : ''}>DELIVERED</option>
                                                <option value="CANCELLED" ${o.orderStatus == 'CANCELLED' ? 'selected' : ''}>CANCELLED</option>
                                            </select>
                                            <button type="submit" class="btn btn-secondary btn-sm">Update</button>
                                        </form>
                                    </td>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/admin?action=orderDetails&id=${o.orderId}"
                                           class="btn btn-outline btn-sm">View</a>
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
