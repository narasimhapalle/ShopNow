package com.shopnow.model;

import java.math.BigDecimal;
import java.math.RoundingMode;

/**
 * JavaBean representing a shopping cart entry in the cart_items table.
 */
public class CartItem {

    private int cartItemId;
    private int userId;
    private int productId;
    private int quantity;
    private Product product;

    public CartItem() {
    }

    public int getCartItemId() {
        return cartItemId;
    }

    public void setCartItemId(int cartItemId) {
        this.cartItemId = cartItemId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    public BigDecimal getLineTotal() {
        if (product == null) {
            return BigDecimal.ZERO;
        }
        return product.getDiscountedPrice()
                .multiply(BigDecimal.valueOf(quantity))
                .setScale(2, RoundingMode.HALF_UP);
    }
}
