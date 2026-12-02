<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Checkout - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <h1 style="color: var(--sn-navy); margin-bottom: 16px;">Checkout</h1>

            <c:if test="${not empty requestScope.error}">
                <div class="alert alert-danger"><c:out value="${requestScope.error}"/></div>
            </c:if>

            <form id="checkoutForm" action="${pageContext.request.contextPath}/checkout" method="post">
                <div class="cart-layout">
                    <div>
                        <!-- Step 1: Delivery Address -->
                        <div class="surface-card" style="margin-bottom: 20px;">
                            <h2 style="font-size: 1.15rem; color: var(--sn-navy); margin-bottom: 14px;">
                                1. Select Delivery Address
                            </h2>

                            <c:if test="${not empty addresses}">
                                <div class="address-grid">
                                    <c:forEach var="addr" items="${addresses}" varStatus="st">
                                        <label class="address-option">
                                            <input type="radio" name="addressId" value="${addr.addressId}"
                                                   ${st.first ? 'checked' : ''}
                                                   onclick="toggleNewAddressBox(false)">
                                            <div>
                                                <strong><c:out value="${sessionScope.user.fullName}"/></strong>
                                                <div style="font-size: 0.9rem; color: var(--sn-text); margin-top: 3px;">
                                                    <c:out value="${addr.formattedAddress}"/>
                                                </div>
                                            </div>
                                        </label>
                                    </c:forEach>

                                    <label class="address-option">
                                        <input type="radio" name="addressId" value="new"
                                               onclick="toggleNewAddressBox(true)">
                                        <div>
                                            <strong>+ Deliver to a New Address</strong>
                                            <div style="font-size: 0.85rem; color: var(--sn-muted);">Add a new street address and PIN code</div>
                                        </div>
                                    </label>
                                </div>
                            </c:if>

                            <div id="newAddressFields" style="${empty addresses ? '' : 'display:none;'} margin-top: 16px; padding-top: 16px; border-top: 1px solid var(--sn-border);">
                                <c:if test="${empty addresses}">
                                    <input type="hidden" name="addressId" value="new">
                                </c:if>

                                <div class="form-group">
                                    <label for="addressLine" class="form-label">Address Line (House No, Street, Area)</label>
                                    <input type="text" id="addressLine" name="addressLine" class="form-control"
                                           value="<c:out value='${param.addressLine}'/>"
                                           placeholder="Flat 402, Madhapur Main Road">
                                </div>

                                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 12px;">
                                    <div class="form-group">
                                        <label for="city" class="form-label">City</label>
                                        <input type="text" id="city" name="city" class="form-control"
                                               value="<c:out value='${param.city}'/>" placeholder="Hyderabad">
                                    </div>
                                    <div class="form-group">
                                        <label for="state" class="form-label">State</label>
                                        <input type="text" id="state" name="state" class="form-control"
                                               value="<c:out value='${param.state}'/>" placeholder="Telangana">
                                    </div>
                                    <div class="form-group">
                                        <label for="pincode" class="form-label">PIN Code</label>
                                        <input type="text" id="pincode" name="pincode" class="form-control" maxlength="6"
                                               value="<c:out value='${param.pincode}'/>" placeholder="500081">
                                    </div>
                                    <div class="form-group">
                                        <label for="country" class="form-label">Country</label>
                                        <input type="text" id="country" name="country" class="form-control" value="India">
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Step 2: Payment Method -->
                        <div class="surface-card">
                            <h2 style="font-size: 1.15rem; color: var(--sn-navy); margin-bottom: 14px;">
                                2. Payment Method
                            </h2>
                            <label class="address-option" style="border-color: var(--sn-primary); background: #fff7ed;">
                                <input type="radio" name="paymentMethod" value="CASH_ON_DELIVERY" checked>
                                <div>
                                    <strong>Cash on Delivery (COD)</strong>
                                    <div style="font-size: 0.86rem; color: var(--sn-muted);">
                                        Pay in cash or UPI at your doorstep upon delivery.
                                    </div>
                                </div>
                            </label>
                        </div>
                    </div>

                    <!-- Order Summary Sidebar -->
                    <aside class="surface-card summary-card">
                        <h2 style="font-size: 1.12rem; color: var(--sn-navy); margin-bottom: 14px; padding-bottom: 10px; border-bottom: 1px solid var(--sn-border);">
                            Order Summary
                        </h2>

                        <div style="display: flex; flex-direction: column; gap: 10px; margin-bottom: 16px;">
                            <c:forEach var="item" items="${cartItems}">
                                <div style="display: flex; justify-content: space-between; gap: 10px; font-size: 0.88rem;">
                                    <span>
                                        <c:out value="${item.product.productName}"/>
                                        <strong>&times;<c:out value="${item.quantity}"/></strong>
                                    </span>
                                    <span style="white-space: nowrap;">
                                        &#8377;<fmt:formatNumber value="${item.lineTotal}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                    </span>
                                </div>
                            </c:forEach>
                        </div>

                        <div class="summary-row">
                            <span>Delivery</span>
                            <span style="color: var(--sn-success); font-weight: 600;">FREE</span>
                        </div>
                        <div class="summary-total">
                            <span>Payable Amount</span>
                            <span>&#8377;<fmt:formatNumber value="${cartTotal}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
                        </div>

                        <button type="submit" class="btn btn-primary btn-block">
                            Place Order (Cash on Delivery)
                        </button>
                        <a href="${pageContext.request.contextPath}/cart" class="btn btn-outline btn-block" style="margin-top: 10px;">
                            Back to Cart
                        </a>
                    </aside>
                </div>
            </form>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
