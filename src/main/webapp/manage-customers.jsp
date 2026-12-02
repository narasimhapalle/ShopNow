<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customers - ShopNow Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <h1 style="color: var(--sn-navy); margin-bottom: 16px;">Registered Customers</h1>
            <%@ include file="/WEB-INF/jspf/admin-nav.jspf" %>

            <c:if test="${not empty selectedCustomer}">
                <div class="surface-card" style="margin-bottom: 22px; border-left: 4px solid var(--sn-blue);">
                    <h2 style="font-size: 1.15rem; color: var(--sn-navy); margin-bottom: 10px;">
                        Customer Details: <c:out value="${selectedCustomer.fullName}"/>
                    </h2>
                    <p style="font-size: 0.9rem; margin-bottom: 12px;">
                        <strong>Email:</strong> <c:out value="${selectedCustomer.email}"/> &nbsp;|&nbsp;
                        <strong>Phone:</strong> <c:out value="${selectedCustomer.phone}"/> &nbsp;|&nbsp;
                        <strong>Orders Placed:</strong> <c:out value="${customerOrders.size()}"/>
                    </p>
                    <c:if test="${not empty customerAddresses}">
                        <div style="font-size: 0.88rem;">
                            <strong>Saved Addresses:</strong>
                            <ul style="margin-left: 18px; margin-top: 4px;">
                                <c:forEach var="addr" items="${customerAddresses}">
                                    <li><c:out value="${addr.formattedAddress}"/></li>
                                </c:forEach>
                            </ul>
                        </div>
                    </c:if>
                </div>
            </c:if>

            <div class="surface-card">
                <div class="table-responsive">
                    <table class="sn-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Full Name</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>Joined On</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${customers}">
                                <tr>
                                    <td>#<c:out value="${u.userId}"/></td>
                                    <td><strong><c:out value="${u.fullName}"/></strong></td>
                                    <td><c:out value="${u.email}"/></td>
                                    <td><c:out value="${u.phone}"/></td>
                                    <td><fmt:formatDate value="${u.createdAt}" pattern="dd MMM yyyy"/></td>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/admin?action=customers&id=${u.userId}"
                                           class="btn btn-outline btn-sm">View Details</a>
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
