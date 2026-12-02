<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <div style="display: flex; justify-content: space-between; align-items: center; gap: 12px; flex-wrap: wrap; margin-bottom: 16px;">
                <div>
                    <h1 style="color: var(--sn-navy);">Admin Dashboard</h1>
                    <p style="color: var(--sn-muted); font-size: 0.9rem;">
                        Welcome back, <c:out value="${sessionScope.user.fullName}"/>
                    </p>
                </div>
                <a href="${pageContext.request.contextPath}/admin?action=addProduct" class="btn btn-primary">
                    + Add Product
                </a>
            </div>

            <%@ include file="/WEB-INF/jspf/admin-nav.jspf" %>

            <!-- KPI Cards -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-label">Total Products</div>
                    <div class="stat-value"><c:out value="${totalProducts}"/></div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Registered Customers</div>
                    <div class="stat-value"><c:out value="${totalCustomers}"/></div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Total Orders</div>
                    <div class="stat-value"><c:out value="${totalOrders}"/></div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Total Sales (Active)</div>
                    <div class="stat-value" style="color: var(--sn-success);">
                        &#8377;<fmt:formatNumber value="${totalSales}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                    </div>
                </div>
            </div>

            <!-- Recent Orders -->
            <div class="surface-card">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px;">
                    <h2 style="font-size: 1.15rem; color: var(--sn-navy);">Recent Orders</h2>
                    <a href="${pageContext.request.contextPath}/admin?action=orders" class="sn-section-link">
                        Manage All Orders &rarr;
                    </a>
                </div>

                <div class="table-responsive">
                    <table class="sn-table">
                        <thead>
                            <tr>
                                <th>Order ID</th>
                                <th>Customer</th>
                                <th>Date</th>
                                <th>Total (&#8377;)</th>
                                <th>Payment</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="o" items="${recentOrders}">
                                <tr>
                                    <td><strong>#SN-<c:out value="${o.orderId}"/></strong></td>
                                    <td>
                                        <c:out value="${o.customerName}"/><br>
                                        <small style="color: var(--sn-muted);"><c:out value="${o.customerEmail}"/></small>
                                    </td>
                                    <td><fmt:formatDate value="${o.orderedAt}" pattern="dd MMM yyyy, hh:mm a"/></td>
                                    <td><strong>&#8377;<fmt:formatNumber value="${o.totalAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/></strong></td>
                                    <td><c:out value="${o.paymentStatus}"/></td>
                                    <td>
                                        <span class="status-badge status-${o.orderStatus}">
                                            <c:out value="${o.orderStatus}"/>
                                        </span>
                                    </td>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/admin?action=orderDetails&id=${o.orderId}"
                                           class="btn btn-outline btn-sm">Inspect</a>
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
