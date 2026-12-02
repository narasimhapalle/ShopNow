<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="auth-wrapper">
            <div class="auth-card">
                <h1 class="auth-title">Welcome Back</h1>
                <p class="auth-subtitle">Sign in to your ShopNow account</p>

                <c:if test="${param.registered == 'true'}">
                    <div class="alert alert-success">Registration successful! Please sign in with your credentials.</div>
                </c:if>
                <c:if test="${param.logout == 'true'}">
                    <div class="alert alert-info">You have been signed out safely.</div>
                </c:if>
                <c:if test="${not empty requestScope.error}">
                    <div class="alert alert-danger"><c:out value="${requestScope.error}"/></div>
                </c:if>

                <form id="loginForm" action="${pageContext.request.contextPath}/login" method="post" novalidate>
                    <input type="hidden" name="redirect" value="<c:out value='${param.redirect}'/>">

                    <div class="form-group">
                        <label for="loginEmail" class="form-label">Email Address</label>
                        <input type="email" id="loginEmail" name="email" class="form-control"
                               value="<c:out value='${requestScope.email}'/>"
                               placeholder="you@example.com" required>
                        <span id="loginEmailError" class="field-error"></span>
                    </div>

                    <div class="form-group">
                        <label for="loginPassword" class="form-label">Password</label>
                        <input type="password" id="loginPassword" name="password" class="form-control"
                               placeholder="Enter your password" required>
                        <span id="loginPasswordError" class="field-error"></span>
                    </div>

                    <button type="submit" class="btn btn-primary btn-block">Sign In</button>
                </form>

                <div class="auth-footer">
                    New to ShopNow? <a href="${pageContext.request.contextPath}/register">Create an account</a>
                </div>

                <div class="demo-box">
                    <div><strong>Demo Customer:</strong> rahul@shopnow.com / Customer@123</div>
                    <div><strong>Demo Admin:</strong> admin@shopnow.com / Admin@123</div>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
