/* ==========================================================================
   ShopNow Client-Side JavaScript
   Note: Client-side validation improves UX and complements backend validation.
   ========================================================================== */

document.addEventListener("DOMContentLoaded", function () {
    initRegisterValidation();
    initLoginValidation();
    initProductFormValidation();
    initDeleteConfirmations();
});

function setFieldError(inputId, message) {
    var errorEl = document.getElementById(inputId + "Error");
    if (errorEl) {
        errorEl.textContent = message || "";
    }
}

function isValidEmail(email) {
    return /^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/.test(email.trim());
}

function isValidPhone(phone) {
    return /^[6-9]\d{9}$/.test(phone.trim());
}

function initRegisterValidation() {
    var form = document.getElementById("registerForm");
    if (!form) return;

    form.addEventListener("submit", function (e) {
        var valid = true;

        var fullName = document.getElementById("fullName").value.trim();
        var email = document.getElementById("email").value.trim();
        var phone = document.getElementById("phone").value.trim();
        var password = document.getElementById("password").value;
        var confirmPassword = document.getElementById("confirmPassword").value;

        setFieldError("fullName", "");
        setFieldError("email", "");
        setFieldError("phone", "");
        setFieldError("password", "");
        setFieldError("confirmPassword", "");

        if (fullName.length < 2 || fullName.length > 100) {
            setFieldError("fullName", "Enter your full name (2 to 100 characters).");
            valid = false;
        }
        if (!isValidEmail(email)) {
            setFieldError("email", "Enter a valid email address.");
            valid = false;
        }
        if (!isValidPhone(phone)) {
            setFieldError("phone", "Enter a valid 10-digit mobile number starting with 6-9.");
            valid = false;
        }
        if (password.length < 6 || password.length > 64) {
            setFieldError("password", "Password must be at least 6 characters.");
            valid = false;
        }
        if (password !== confirmPassword) {
            setFieldError("confirmPassword", "Passwords do not match.");
            valid = false;
        }

        if (!valid) {
            e.preventDefault();
        }
    });
}

function initLoginValidation() {
    var form = document.getElementById("loginForm");
    if (!form) return;

    form.addEventListener("submit", function (e) {
        var valid = true;
        var email = document.getElementById("loginEmail").value.trim();
        var password = document.getElementById("loginPassword").value;

        setFieldError("loginEmail", "");
        setFieldError("loginPassword", "");

        if (!isValidEmail(email)) {
            setFieldError("loginEmail", "Please enter a valid email address.");
            valid = false;
        }
        if (!password) {
            setFieldError("loginPassword", "Please enter your password.");
            valid = false;
        }

        if (!valid) {
            e.preventDefault();
        }
    });
}

function initProductFormValidation() {
    var form = document.getElementById("productForm");
    if (!form) return;

    form.addEventListener("submit", function (e) {
        var name = document.getElementById("productName").value.trim();
        var price = parseFloat(document.getElementById("price").value);
        var discount = parseFloat(document.getElementById("discount").value || "0");
        var stock = parseInt(document.getElementById("stockQuantity").value, 10);

        if (name.length < 2) {
            alert("Product name must be at least 2 characters.");
            e.preventDefault();
            return;
        }
        if (isNaN(price) || price <= 0) {
            alert("Please enter a valid price greater than 0.");
            e.preventDefault();
            return;
        }
        if (isNaN(discount) || discount < 0 || discount > 95) {
            alert("Discount must be between 0% and 95%.");
            e.preventDefault();
            return;
        }
        if (isNaN(stock) || stock < 0) {
            alert("Stock quantity cannot be negative.");
            e.preventDefault();
        }
    });
}

function initDeleteConfirmations() {
    var forms = document.querySelectorAll(".confirm-delete-form");
    forms.forEach(function (f) {
        f.addEventListener("submit", function (e) {
            var msg = f.getAttribute("data-confirm") || "Are you sure you want to delete this item?";
            if (!window.confirm(msg)) {
                e.preventDefault();
            }
        });
    });
}

function validateQuantityInput(input, maxStock) {
    var val = parseInt(input.value, 10);
    if (isNaN(val) || val < 1) {
        input.value = 1;
    } else if (maxStock > 0 && val > maxStock) {
        input.value = maxStock;
    }
}

document.addEventListener("DOMContentLoaded", function () {
    initCheckoutValidation();
    initPasswordChangeValidation();
});

function toggleNewAddressBox(show) {
    var box = document.getElementById("newAddressFields");
    if (box) {
        box.style.display = show ? "block" : "none";
    }
}

function initCheckoutValidation() {
    var form = document.getElementById("checkoutForm");
    if (!form) return;

    form.addEventListener("submit", function (e) {
        var selected = form.querySelector('input[name="addressId"]:checked');
        var isNew = !selected || selected.value === "new";
        if (!isNew) return;

        var line = (document.getElementById("addressLine").value || "").trim();
        var city = (document.getElementById("city").value || "").trim();
        var state = (document.getElementById("state").value || "").trim();
        var pin = (document.getElementById("pincode").value || "").trim();

        if (line.length < 5 || !city || !state) {
            alert("Please enter your complete street address, city, and state.");
            e.preventDefault();
            return;
        }
        if (!/^\d{6}$/.test(pin)) {
            alert("Please enter a valid 6-digit Indian PIN code.");
            e.preventDefault();
        }
    });
}

function initPasswordChangeValidation() {
    var form = document.getElementById("changePasswordForm");
    if (!form) return;

    form.addEventListener("submit", function (e) {
        var np = document.getElementById("newPassword").value;
        var cp = document.getElementById("confirmNewPassword").value;
        if (np.length < 6) {
            alert("New password must be at least 6 characters.");
            e.preventDefault();
            return;
        }
        if (np !== cp) {
            alert("New password and confirmation do not match.");
            e.preventDefault();
        }
    });
}

document.addEventListener("DOMContentLoaded", function () {
    initMobileMenu();
    initSearchValidation();
    initHeroCarousel();
    initAdminImagePreview();
});

function initMobileMenu() {
    var btn = document.getElementById("mobileNavToggle");
    var nav = document.getElementById("headerNavActions");
    if (!btn || !nav) return;

    btn.addEventListener("click", function () {
        nav.classList.toggle("open");
    });
}

function initSearchValidation() {
    var form = document.getElementById("headerSearchForm");
    var input = document.getElementById("headerSearchInput");
    if (!form || !input) return;

    form.addEventListener("submit", function () {
        input.value = input.value.trim();
    });
}

function initHeroCarousel() {
    var carousel = document.getElementById("heroCarousel");
    if (!carousel) return;

    var slides = carousel.querySelectorAll(".hero-slide");
    var dots = carousel.querySelectorAll(".carousel-dot");
    var prevBtn = document.getElementById("heroPrev");
    var nextBtn = document.getElementById("heroNext");
    if (slides.length === 0) return;

    var current = 0;

    function showSlide(index) {
        current = (index + slides.length) % slides.length;
        slides.forEach(function (s, idx) {
            s.classList.toggle("active", idx === current);
        });
        dots.forEach(function (d, idx) {
            d.classList.toggle("active", idx === current);
        });
    }

    if (prevBtn) {
        prevBtn.addEventListener("click", function () { showSlide(current - 1); });
    }
    if (nextBtn) {
        nextBtn.addEventListener("click", function () { showSlide(current + 1); });
    }
    dots.forEach(function (dot) {
        dot.addEventListener("click", function () {
            var idx = parseInt(dot.getAttribute("data-slide"), 10);
            if (!isNaN(idx)) showSlide(idx);
        });
    });

    setInterval(function () {
        showSlide(current + 1);
    }, 6000);
}

function initAdminImagePreview() {
    var preview = document.getElementById("productImagePreview");
    var fileInput = document.getElementById("imageFile");
    var urlInput = document.getElementById("imageUrl");
    if (!preview) return;

    var fallback = preview.getAttribute("data-fallback");
    var ctx = preview.getAttribute("data-ctx") || "";

    if (fileInput) {
        fileInput.addEventListener("change", function () {
            if (fileInput.files && fileInput.files[0]) {
                var reader = new FileReader();
                reader.onload = function (ev) {
                    preview.src = ev.target.result;
                };
                reader.readAsDataURL(fileInput.files[0]);
            }
        });
    }

    if (urlInput) {
        urlInput.addEventListener("input", function () {
            var val = urlInput.value.trim();
            if (!val) {
                preview.src = fallback;
            } else if (val.startsWith("http://") || val.startsWith("https://")) {
                preview.src = val;
            } else {
                preview.src = ctx + "/" + val.replace(/^\/+/, "");
            }
        });
    }
}
