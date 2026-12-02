<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="auth-wrapper">
            <div class="auth-card">
                <h1 class="auth-title">Create Account</h1>
                <p class="auth-subtitle">Join ShopNow — Everything You Love, One Click Away.</p>

                <c:if test="${not empty requestScope.error}">
                    <div class="alert alert-danger"><c:out value="${requestScope.error}"/></div>
                </c:if>

                <form id="registerForm" action="${pageContext.request.contextPath}/register" method="post" novalidate>
                    <div class="form-group">
                        <label for="fullName" class="form-label">Full Name</label>
                        <input type="text" id="fullName" name="fullName" class="form-control"
                               value="<c:out value='${requestScope.fullName}'/>"
                               placeholder="Enter your full name" required>
                        <span id="fullNameError" class="field-error"></span>
                    </div>

                    <div class="form-group">
                        <label for="email" class="form-label">Email Address</label>
                        <input type="email" id="email" name="email" class="form-control"
                               value="<c:out value='${requestScope.email}'/>"
                               placeholder="you@example.com" required>
                        <span id="emailError" class="field-error"></span>
                    </div>

                    <div class="form-group">
                        <label for="phone" class="form-label">Phone Number (10-digit Indian Mobile)</label>
                        <input type="tel" id="phone" name="phone" class="form-control"
                               value="<c:out value='${requestScope.phone}'/>"
                               placeholder="e.g. 9876543210" maxlength="10" required>
                        <span id="phoneError" class="field-error"></span>
                    </div>

                    <div class="form-group">
                        <label for="password" class="form-label">Password</label>
                        <input type="password" id="password" name="password" class="form-control"
                               placeholder="Minimum 6 characters" required>
                        <span id="passwordError" class="field-error"></span>
                    </div>

                    <div class="form-group">
                        <label for="confirmPassword" class="form-label">Confirm Password</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control"
                               placeholder="Re-enter password" required>
                        <span id="confirmPasswordError" class="field-error"></span>
                    </div>

                    <button type="submit" class="btn btn-primary btn-block">Create ShopNow Account</button>
                </form>

                <div class="auth-footer">
                    Already have an account? <a href="${pageContext.request.contextPath}/login">Sign in</a>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
