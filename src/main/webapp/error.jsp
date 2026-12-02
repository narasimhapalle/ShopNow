<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Something Went Wrong - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <div class="surface-card" style="max-width: 620px; margin: 24px auto; text-align: center;">
                <h1 style="font-size: 1.7rem; color: var(--sn-navy); margin-bottom: 10px;">
                    Oops! Request Could Not Be Completed
                </h1>
                <p style="color: var(--sn-muted); margin-bottom: 18px;">
                    <c:choose>
                        <c:when test="${not empty requestScope.errorMessage}">
                            <c:out value="${requestScope.errorMessage}"/>
                        </c:when>
                        <c:otherwise>
                            The page you requested was not found or an unexpected error occurred.
                        </c:otherwise>
                    </c:choose>
                </p>
                <a href="${pageContext.request.contextPath}/home" class="btn btn-primary">Back to ShopNow Home</a>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
