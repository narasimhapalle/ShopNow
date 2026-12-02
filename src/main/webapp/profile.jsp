<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <h1 style="color: var(--sn-navy); margin-bottom: 16px;">Account Profile</h1>

            <c:if test="${param.msg == 'profileUpdated'}">
                <div class="alert alert-success">Profile information updated successfully.</div>
            </c:if>
            <c:if test="${param.msg == 'passwordUpdated'}">
                <div class="alert alert-success">Password changed successfully.</div>
            </c:if>
            <c:if test="${param.msg == 'addressAdded'}">
                <div class="alert alert-success">New delivery address added.</div>
            </c:if>
            <c:if test="${param.msg == 'addressDeleted'}">
                <div class="alert alert-info">Delivery address removed.</div>
            </c:if>
            <c:if test="${param.error == 'addressInUse'}">
                <div class="alert alert-danger">Cannot delete this address because it is linked to an existing order.</div>
            </c:if>

            <div class="profile-grid">
                <!-- Personal Information -->
                <div class="surface-card">
                    <h2 style="font-size: 1.15rem; color: var(--sn-navy); margin-bottom: 14px;">Personal Details</h2>

                    <c:if test="${not empty requestScope.profileError}">
                        <div class="alert alert-danger"><c:out value="${requestScope.profileError}"/></div>
                    </c:if>

                    <form action="${pageContext.request.contextPath}/profile" method="post">
                        <input type="hidden" name="action" value="updateProfile">

                        <div class="form-group">
                            <label for="profileName" class="form-label">Full Name</label>
                            <input type="text" id="profileName" name="fullName" class="form-control"
                                   value="<c:out value='${profileUser.fullName}'/>" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Email Address</label>
                            <input type="email" class="form-control" value="<c:out value='${profileUser.email}'/>" disabled>
                        </div>
                        <div class="form-group">
                            <label for="profilePhone" class="form-label">Mobile Number</label>
                            <input type="tel" id="profilePhone" name="phone" class="form-control" maxlength="10"
                                   value="<c:out value='${profileUser.phone}'/>" required>
                        </div>
                        <button type="submit" class="btn btn-primary">Save Profile</button>
                    </form>
                </div>

                <!-- Change Password -->
                <div class="surface-card">
                    <h2 style="font-size: 1.15rem; color: var(--sn-navy); margin-bottom: 14px;">Change Password</h2>

                    <c:if test="${not empty requestScope.passwordError}">
                        <div class="alert alert-danger"><c:out value="${requestScope.passwordError}"/></div>
                    </c:if>

                    <form id="changePasswordForm" action="${pageContext.request.contextPath}/profile" method="post">
                        <input type="hidden" name="action" value="changePassword">

                        <div class="form-group">
                            <label for="currentPassword" class="form-label">Current Password</label>
                            <input type="password" id="currentPassword" name="currentPassword" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="newPassword" class="form-label">New Password</label>
                            <input type="password" id="newPassword" name="newPassword" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="confirmNewPassword" class="form-label">Confirm New Password</label>
                            <input type="password" id="confirmNewPassword" name="confirmPassword" class="form-control" required>
                        </div>
                        <button type="submit" class="btn btn-secondary">Update Password</button>
                    </form>
                </div>
            </div>

            <!-- Saved Delivery Addresses -->
            <div class="surface-card" style="margin-top: 22px;">
                <h2 style="font-size: 1.15rem; color: var(--sn-navy); margin-bottom: 14px;">Saved Delivery Addresses</h2>

                <c:if test="${not empty requestScope.addressError}">
                    <div class="alert alert-danger"><c:out value="${requestScope.addressError}"/></div>
                </c:if>

                <c:if test="${not empty addresses}">
                    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 14px; margin-bottom: 22px;">
                        <c:forEach var="addr" items="${addresses}">
                            <div style="border: 1px solid var(--sn-border); border-radius: 10px; padding: 14px; display: flex; justify-content: space-between; align-items: start; gap: 10px;">
                                <div style="font-size: 0.9rem;">
                                    <c:out value="${addr.formattedAddress}"/>
                                </div>
                                <form action="${pageContext.request.contextPath}/profile" method="post"
                                      class="confirm-delete-form" data-confirm="Remove this address?">
                                    <input type="hidden" name="action" value="deleteAddress">
                                    <input type="hidden" name="addressId" value="${addr.addressId}">
                                    <button type="submit" class="btn btn-outline btn-sm" style="color: var(--sn-danger);">Delete</button>
                                </form>
                            </div>
                        </c:forEach>
                    </div>
                </c:if>

                <h3 style="font-size: 1rem; color: var(--sn-navy); margin-bottom: 12px;">Add New Address</h3>
                <form action="${pageContext.request.contextPath}/profile" method="post">
                    <input type="hidden" name="action" value="addAddress">
                    <div class="form-group">
                        <label for="profAddressLine" class="form-label">Address Line</label>
                        <input type="text" id="profAddressLine" name="addressLine" class="form-control" required>
                    </div>
                    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 12px;">
                        <div class="form-group">
                            <label for="profCity" class="form-label">City</label>
                            <input type="text" id="profCity" name="city" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="profState" class="form-label">State</label>
                            <input type="text" id="profState" name="state" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="profPincode" class="form-label">PIN Code</label>
                            <input type="text" id="profPincode" name="pincode" class="form-control" maxlength="6" required>
                        </div>
                        <div class="form-group">
                            <label for="profCountry" class="form-label">Country</label>
                            <input type="text" id="profCountry" name="country" class="form-control" value="India">
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary">Add Address</button>
                </form>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
