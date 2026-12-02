<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopNow - Everything You Love, One Click Away.</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <!-- Interactive Promotional Hero Carousel -->
            <section class="hero-carousel" id="heroCarousel">
                <div class="hero-slide active hero-slide-1">
                    <div class="hero-banner-inner">
                        <div>
                            <span class="hero-tag">ShopNow Mega Savings Festival</span>
                            <h1 class="hero-title">Everything You Love, One Click Away.</h1>
                            <p class="hero-subtitle">
                                Discover curated electronics, 5G smartphones, trendy fashion, footwear, and modern
                                home furniture at unbeatable prices with Cash on Delivery across India.
                            </p>
                            <div class="hero-cta-group">
                                <a href="${pageContext.request.contextPath}/products?sort=discount" class="btn btn-primary">
                                    Shop Today's Deals
                                </a>
                                <a href="${pageContext.request.contextPath}/products" class="btn btn-outline">
                                    Explore All Products
                                </a>
                            </div>
                        </div>
                        <div class="hero-highlights">
                            <div class="hero-stat-card">
                                <strong>Up to 35% OFF</strong>
                                <span>Top Electronics &amp; Smartwatches</span>
                            </div>
                            <div class="hero-stat-card">
                                <strong>Cash on Delivery</strong>
                                <span>Available on all orders</span>
                            </div>
                            <div class="hero-stat-card">
                                <strong>7 Categories</strong>
                                <span>Handpicked quality brands</span>
                            </div>
                            <div class="hero-stat-card">
                                <strong>Fast Dispatch</strong>
                                <span>Pan-India doorstep delivery</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="hero-slide hero-slide-2">
                    <div class="hero-banner-inner">
                        <div>
                            <span class="hero-tag">Tech &amp; 5G Bonanza</span>
                            <h1 class="hero-title">Power Up With Next-Gen Laptops &amp; 5G Mobiles.</h1>
                            <p class="hero-subtitle">
                                Save big on AeroBook laptops, flagship 5G smartphones, ANC wireless headphones,
                                and mirrorless cameras.
                            </p>
                            <div class="hero-cta-group">
                                <a href="${pageContext.request.contextPath}/products?categoryId=1" class="btn btn-primary">
                                    Shop Electronics
                                </a>
                                <a href="${pageContext.request.contextPath}/products?categoryId=2" class="btn btn-outline">
                                    Explore 5G Mobiles
                                </a>
                            </div>
                        </div>
                        <div class="hero-highlights">
                            <div class="hero-stat-card">
                                <strong>15% OFF</strong>
                                <span>ShopNow AeroBook 15 Laptop</span>
                            </div>
                            <div class="hero-stat-card">
                                <strong>25% OFF</strong>
                                <span>SoundPulse ANC Headphones</span>
                            </div>
                            <div class="hero-stat-card">
                                <strong>120Hz AMOLED</strong>
                                <span>NovaPhone X1 5G Series</span>
                            </div>
                            <div class="hero-stat-card">
                                <strong>30% OFF</strong>
                                <span>True Wireless Earbuds</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="hero-slide hero-slide-3">
                    <div class="hero-banner-inner">
                        <div>
                            <span class="hero-tag">Style &amp; Workspace Refresh</span>
                            <h1 class="hero-title">Upgrade Your Wardrobe &amp; Home Studio.</h1>
                            <p class="hero-subtitle">
                                Shop combed-cotton apparel, running sneakers, ergonomic mesh chairs, and solid oak desks
                                delivered straight to your doorstep.
                            </p>
                            <div class="hero-cta-group">
                                <a href="${pageContext.request.contextPath}/products?categoryId=3" class="btn btn-primary">
                                    Shop Fashion
                                </a>
                                <a href="${pageContext.request.contextPath}/products?categoryId=5" class="btn btn-outline">
                                    Home &amp; Furniture
                                </a>
                            </div>
                        </div>
                        <div class="hero-highlights">
                            <div class="hero-stat-card">
                                <strong>Up to 30% OFF</strong>
                                <span>Running &amp; Street Sneakers</span>
                            </div>
                            <div class="hero-stat-card">
                                <strong>22% OFF</strong>
                                <span>ErgoComfort Office Chairs</span>
                            </div>
                            <div class="hero-stat-card">
                                <strong>100% Cotton</strong>
                                <span>Everyday Tees &amp; Shirts</span>
                            </div>
                            <div class="hero-stat-card">
                                <strong>7-Day Returns</strong>
                                <span>Easy doorstep replacement</span>
                            </div>
                        </div>
                    </div>
                </div>

                <button type="button" class="carousel-arrow carousel-prev" id="heroPrev" aria-label="Previous slide">&lsaquo;</button>
                <button type="button" class="carousel-arrow carousel-next" id="heroNext" aria-label="Next slide">&rsaquo;</button>
                <div class="carousel-dots" id="heroDots">
                    <button type="button" class="carousel-dot active" data-slide="0" aria-label="Slide 1"></button>
                    <button type="button" class="carousel-dot" data-slide="1" aria-label="Slide 2"></button>
                    <button type="button" class="carousel-dot" data-slide="2" aria-label="Slide 3"></button>
                </div>
            </section>

            <!-- Quick Category Strip -->
            <div class="category-strip">
                <c:forEach var="cat" items="${categories}">
                    <a href="${pageContext.request.contextPath}/products?categoryId=${cat.categoryId}" class="category-chip">
                        <c:out value="${cat.categoryName}"/>
                    </a>
                </c:forEach>
            </div>

            <!-- 1. Featured Products -->
            <section class="sn-section">
                <div class="sn-section-header">
                    <h2 class="sn-section-title">Featured Products</h2>
                    <a href="${pageContext.request.contextPath}/products" class="sn-section-link">View All &rarr;</a>
                </div>
                <div class="product-grid">
                    <c:forEach var="p" items="${featuredProducts}">
                        <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                    </c:forEach>
                </div>
            </section>

            <!-- 2. Today's Deals -->
            <section class="sn-section">
                <div class="sn-section-header">
                    <h2 class="sn-section-title">Today's Deals</h2>
                    <a href="${pageContext.request.contextPath}/products?sort=discount" class="sn-section-link">See All Deals &rarr;</a>
                </div>
                <div class="product-grid">
                    <c:forEach var="p" items="${todaysDeals}">
                        <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                    </c:forEach>
                </div>
            </section>

            <!-- Promotional Offer Banners -->
            <div class="promo-strip">
                <div class="promo-tile promo-blue">
                    <div>
                        <h3>Upgrade Your Tech</h3>
                        <p>Laptops, ANC headphones &amp; mirrorless cameras starting at &#8377;2,499.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/products?categoryId=1">Shop Electronics &rarr;</a>
                </div>
                <div class="promo-tile promo-orange">
                    <div>
                        <h3>5G Smartphone Fest</h3>
                        <p>AMOLED displays, flagship cameras &amp; instant discounts.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/products?categoryId=2">Explore Mobiles &rarr;</a>
                </div>
                <div class="promo-tile promo-teal">
                    <div>
                        <h3>Refresh Your Workspace</h3>
                        <p>Ergonomic chairs, solid wood desks &amp; smart lighting.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/products?categoryId=5">Shop Home &amp; Furniture &rarr;</a>
                </div>
            </div>

            <!-- 3. Best Sellers -->
            <section class="sn-section">
                <div class="sn-section-header">
                    <h2 class="sn-section-title">Best Sellers</h2>
                    <a href="${pageContext.request.contextPath}/products" class="sn-section-link">View All &rarr;</a>
                </div>
                <div class="product-grid">
                    <c:forEach var="p" items="${bestSellers}">
                        <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                    </c:forEach>
                </div>
            </section>

            <!-- 4. Trending Products -->
            <section class="sn-section">
                <div class="sn-section-header">
                    <h2 class="sn-section-title">Trending Products</h2>
                    <a href="${pageContext.request.contextPath}/products?sort=newest" class="sn-section-link">View All &rarr;</a>
                </div>
                <div class="product-grid">
                    <c:forEach var="p" items="${trendingProducts}">
                        <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                    </c:forEach>
                </div>
            </section>

            <!-- 5. Electronics -->
            <section class="sn-section">
                <div class="sn-section-header">
                    <h2 class="sn-section-title">Electronics</h2>
                    <a href="${pageContext.request.contextPath}/products?categoryId=1" class="sn-section-link">More Electronics &rarr;</a>
                </div>
                <div class="product-grid">
                    <c:forEach var="p" items="${electronicsProducts}">
                        <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                    </c:forEach>
                </div>
            </section>

            <!-- 6. Fashion -->
            <section class="sn-section">
                <div class="sn-section-header">
                    <h2 class="sn-section-title">Fashion</h2>
                    <a href="${pageContext.request.contextPath}/products?categoryId=3" class="sn-section-link">More Fashion &rarr;</a>
                </div>
                <div class="product-grid">
                    <c:forEach var="p" items="${fashionProducts}">
                        <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                    </c:forEach>
                </div>
            </section>

            <!-- 7. Home and Furniture -->
            <section class="sn-section">
                <div class="sn-section-header">
                    <h2 class="sn-section-title">Home and Furniture</h2>
                    <a href="${pageContext.request.contextPath}/products?categoryId=5" class="sn-section-link">More Home &amp; Furniture &rarr;</a>
                </div>
                <div class="product-grid">
                    <c:forEach var="p" items="${homeFurnitureProducts}">
                        <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                    </c:forEach>
                </div>
            </section>

            <!-- 8. Recommended Products -->
            <section class="sn-section">
                <div class="sn-section-header">
                    <h2 class="sn-section-title">Recommended Products</h2>
                    <a href="${pageContext.request.contextPath}/products" class="sn-section-link">Browse Full Catalog &rarr;</a>
                </div>
                <div class="product-grid">
                    <c:forEach var="p" items="${recommendedProducts}">
                        <%@ include file="/WEB-INF/jspf/product-card.jspf" %>
                    </c:forEach>
                </div>
            </section>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
