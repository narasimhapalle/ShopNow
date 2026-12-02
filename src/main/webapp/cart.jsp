<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Shopping Cart - ShopNow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <h1 style="color: var(--sn-navy); margin-bottom: 16px;">Shopping Cart</h1>

            <c:if test="${not empty param.error}">
                <div class="alert alert-danger"><c:out value="${param.error}"/></div>
            </c:if>
            <c:if test="${param.msg == 'added'}">
                <div class="alert alert-success">Item added to your shopping cart.</div>
            </c:if>
            <c:if test="${param.msg == 'updated'}">
                <div class="alert alert-success">Cart quantity updated.</div>
            </c:if>
            <c:if test="${param.msg == 'removed'}">
                <div class="alert alert-info">Item removed from your cart.</div>
            </c:if>
            <c:if test="${param.msg == 'cleared'}">
                <div class="alert alert-info">Your cart has been cleared.</div>
            </c:if>

            <c:choose>
                <c:when test="${empty cartItems}">
                    <div class="surface-card" style="text-align: center; padding: 52px 24px;">
                        <h2 style="color: var(--sn-navy); margin-bottom: 8px;">Your ShopNow Cart is empty</h2>
                        <p style="color: var(--sn-muted); margin-bottom: 20px;">
                            Add electronics, mobiles, fashion, or home essentials to get started.
                        </p>
                        <a href="${pageContext.request.contextPath}/products" class="btn btn-primary">
                            Browse Products
                        </a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="cart-layout">
                        <!-- Cart Items List -->
                        <div class="surface-card" style="padding: 18px 22px;">
                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; padding-bottom: 10px; border-bottom: 1px solid var(--sn-border);">
                                <h2 style="font-size: 1.1rem; color: var(--sn-navy);">
                                    Items (<c:out value="${totalQuantity}"/>)
                                </h2>
                                <form action="${pageContext.request.contextPath}/cart" method="post"
                                      class="confirm-delete-form" data-confirm="Clear all items from your cart?">
                                    <input type="hidden" name="action" value="clear">
                                    <button type="submit" class="btn btn-outline btn-sm">Clear Cart</button>
                                </form>
                            </div>

                            <c:forEach var="item" items="${cartItems}">
                                <c:set var="p" value="${item.product}"/>
                                <div class="cart-item-row">
                                    <a href="${pageContext.request.contextPath}/product?id=${p.productId}" class="cart-item-img">
                                        <c:choose>
                                            <c:when test="${p.externalImage}">
                                                <img src="<c:out value='${p.imageUrl}'/>" alt="<c:out value='${p.productName}'/>"
                                                     onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                            </c:when>
                                            <c:otherwise>
                                                <img src="${pageContext.request.contextPath}/<c:out value='${empty p.imageUrl ? "images/no-image.png" : p.imageUrl}'/>"
                                                     alt="<c:out value='${p.productName}'/>"
                                                     onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                            </c:otherwise>
                                        </c:choose>
                                    </a>

                                    <div class="cart-item-info">
                                        <div class="product-category-tag"><c:out value="${p.categoryName}"/></div>
                                        <a href="${pageContext.request.contextPath}/product?id=${p.productId}"
                                           style="font-weight: 700; font-size: 1.02rem; color: var(--sn-navy);">
                                            <c:out value="${p.productName}"/>
                                        </a>

                                        <div class="product-price-row" style="margin-top: 6px;">
                                            <span class="product-price">
                                                &#8377;<fmt:formatNumber value="${p.discountedPrice}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </span>
                                            <c:if test="${p.discount > 0}">
                                                <span class="product-mrp">
                                                    &#8377;<fmt:formatNumber value="${p.price}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                </span>
                                                <span class="product-save">
                                                    <fmt:formatNumber value="${p.discount}" maxFractionDigits="0"/>% off
                                                </span>
                                            </c:if>
                                        </div>

                                        <c:if test="${p.stockQuantity < item.quantity}">
                                            <div class="alert alert-danger" style="padding: 6px 10px; margin: 6px 0; font-size: 0.82rem;">
                                                Only <c:out value="${p.stockQuantity}"/> left in stock. Please reduce quantity.
                                            </div>
                                        </c:if>

                                        <div class="cart-controls">
                                            <div class="qty-stepper">
                                                <form action="${pageContext.request.contextPath}/cart" method="post" style="display: inline;">
                                                    <input type="hidden" name="action" value="decrease">
                                                    <input type="hidden" name="cartItemId" value="${item.cartItemId}">
                                                    <button type="submit" class="stepper-btn" title="Decrease quantity">&minus;</button>
                                                </form>

                                                <form action="${pageContext.request.contextPath}/cart" method="post" style="display: inline-flex; align-items: center;">
                                                    <input type="hidden" name="action" value="update">
                                                    <input type="hidden" name="cartItemId" value="${item.cartItemId}">
                                                    <input type="number" name="quantity" value="${item.quantity}"
                                                           min="1" max="${p.stockQuantity}"
                                                           class="stepper-input"
                                                           onchange="validateQuantityInput(this, ${p.stockQuantity}); this.form.submit();">
                                                </form>

                                                <form action="${pageContext.request.contextPath}/cart" method="post" style="display: inline;">
                                                    <input type="hidden" name="action" value="increase">
                                                    <input type="hidden" name="cartItemId" value="${item.cartItemId}">
                                                    <button type="submit" class="stepper-btn" title="Increase quantity"
                                                            <c:if test="${item.quantity >= p.stockQuantity}">disabled</c:if>>+</button>
                                                </form>
                                            </div>

                                            <form action="${pageContext.request.contextPath}/cart" method="post">
                                                <input type="hidden" name="action" value="remove">
                                                <input type="hidden" name="cartItemId" value="${item.cartItemId}">
                                                <button type="submit" class="btn btn-outline btn-sm" style="color: var(--sn-danger);">
                                                    Remove
                                                </button>
                                            </form>
                                        </div>
                                    </div>

                                    <div class="cart-item-total">
                                        <span style="font-size: 0.8rem; color: var(--sn-muted);">Line Total</span>
                                        <strong style="font-size: 1.12rem; color: var(--sn-navy);">
                                            &#8377;<fmt:formatNumber value="${item.lineTotal}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                        </strong>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>

                        <!-- Price Summary Card -->
                        <aside class="surface-card summary-card">
                            <h2 style="font-size: 1.12rem; color: var(--sn-navy); margin-bottom: 14px; padding-bottom: 10px; border-bottom: 1px solid var(--sn-border);">
                                Price Details
                            </h2>

                            <div class="summary-row">
                                <span>Price (<c:out value="${totalQuantity}"/> items)</span>
                                <span>&#8377;<fmt:formatNumber value="${mrpTotal}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
                            </div>
                            <div class="summary-row">
                                <span>Discount Savings</span>
                                <span style="color: var(--sn-success); font-weight: 600;">
                                    &minus;&#8377;<fmt:formatNumber value="${totalSavings}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                </span>
                            </div>
                            <div class="summary-row">
                                <span>Delivery Charges</span>
                                <span style="color: var(--sn-success); font-weight: 600;">FREE</span>
                            </div>

                            <div class="summary-total">
                                <span>Total Amount</span>
                                <span>&#8377;<fmt:formatNumber value="${cartTotal}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
                            </div>

                            <c:if test="${hasStockIssue}">
                                <div class="alert alert-danger" style="font-size: 0.84rem;">
                                    Please adjust items exceeding available stock before checkout.
                                </div>
                            </c:if>

                            <c:choose>
                                <c:when test="${hasStockIssue}">
                                    <button type="button" class="btn btn-primary btn-block" disabled>
                                        Proceed to Checkout
                                    </button>
                                </c:when>
                                <c:otherwise>
                                    <a href="${pageContext.request.contextPath}/checkout" class="btn btn-primary btn-block">
                                        Proceed to Checkout &rarr;
                                    </a>
                                </c:otherwise>
                            </c:choose>

                            <a href="${pageContext.request.contextPath}/products" class="btn btn-outline btn-block" style="margin-top: 10px;">
                                Continue Shopping
                            </a>
                        </aside>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
