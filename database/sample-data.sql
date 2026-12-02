-- ============================================================================
-- ShopNow Sample Seed Data
-- Database: shopnow_db
-- Safe & Idempotent: preserves existing records if already present
-- ============================================================================

USE shopnow_db;

-- 1. USERS (BCrypt hashed passwords)
-- Admin login   : admin@shopnow.com / Admin@123
-- Customer login: rahul@shopnow.com / Customer@123
-- Customer login: priya@shopnow.com / Customer@123
INSERT IGNORE INTO users (user_id, full_name, email, phone, password, role) VALUES
(1, 'ShopNow Admin', 'admin@shopnow.com', '9876543210', '$2a$10$xYQHS7duL4dWzJtDwrVXq.iGzUEz.KDpnWrx/Pv1Z8aRO1X7l66iC', 'ADMIN'),
(2, 'Rahul Sharma', 'rahul@shopnow.com', '9848012345', '$2a$10$hoULMYqTrqHyl4CBpmR4K.suiuIldQ41Io/S6mz8KbCraO7cyjN12', 'CUSTOMER'),
(3, 'Priya Nair', 'priya@shopnow.com', '9900112233', '$2a$10$hoULMYqTrqHyl4CBpmR4K.suiuIldQ41Io/S6mz8KbCraO7cyjN12', 'CUSTOMER');

-- 2. ADDRESSES
INSERT IGNORE INTO addresses (address_id, user_id, address_line, city, state, pincode, country) VALUES
(1, 2, 'Flat 402, Cyber Towers Residency, Madhapur', 'Hyderabad', 'Telangana', '500081', 'India'),
(2, 3, '24, 12th Main Road, Indiranagar', 'Bengaluru', 'Karnataka', '560038', 'India');

-- 3. CATEGORIES
INSERT IGNORE INTO categories (category_id, category_name, description) VALUES
(1, 'Electronics', 'Laptops, wireless audio, speakers, cameras, and smart tech essentials'),
(2, 'Mobiles', '5G smartphones, budget phones, and mobile audio gear'),
(3, 'Fashion', 'Everyday casuals, jackets, hoodies, and tailored shirts'),
(4, 'Shoes', 'Running shoes, street sneakers, leather boots, and gym trainers'),
(5, 'Home and Furniture', 'Ergonomic workspace furniture, lighting, and kitchen appliances'),
(6, 'Beauty', 'Skincare serums, moisturizers, fragrances, and cosmetics'),
(7, 'Accessories', 'Smartwatches, backpacks, sunglasses, and leather wallets');

-- 4. PRODUCTS (28 realistic products across 7 categories, prices in INR)
INSERT IGNORE INTO products (product_id, category_id, product_name, description, price, discount, stock_quantity, image_url) VALUES
-- Electronics (1)
(1, 1, 'ShopNow AeroBook 15 Laptop', '15.6-inch Full HD IPS laptop powered by 13th Gen processor, 16GB RAM, 512GB NVMe SSD, backlit keyboard, and up to 10 hours battery life.', 58990.00, 15.00, 18, 'images/products/prod-laptop-pro.jpg'),
(2, 1, 'SoundPulse Wireless ANC Headphones', 'Over-ear active noise cancelling Bluetooth 5.3 headphones with 40mm dynamic drivers, 40-hour playtime, and fast USB-C charging.', 4999.00, 25.00, 42, 'images/products/prod-headphones-anc.jpg'),
(3, 1, 'BassWave Portable Bluetooth Speaker', '20W stereo wireless speaker with deep bass passive radiator, IPX7 waterproof build, and 12-hour outdoor battery backup.', 2499.00, 20.00, 55, 'images/products/prod-bluetooth-speaker.jpg'),
(4, 1, 'OpticPro 24MP Mirrorless Camera', '24.2MP APS-C sensor mirrorless camera with 4K UHD recording, fast hybrid autofocus, and 18-55mm optical stabilization kit lens.', 44990.00, 10.00, 10, 'images/products/prod-dslr-camera.jpg'),

-- Mobiles (2)
(5, 2, 'NovaPhone X1 5G (128GB)', '6.6-inch 120Hz AMOLED display, 50MP OIS dual camera, 5000mAh battery with 67W turbo charging, and 8GB RAM.', 24999.00, 12.00, 34, 'images/products/prod-smartphone-5g.jpg'),
(6, 2, 'ApexPro Max 5G (256GB)', 'Flagship 5G smartphone featuring 108MP triple pro camera, aerospace aluminum frame, 12GB RAM, and wireless fast charging.', 54999.00, 8.00, 15, 'images/products/prod-smartphone-pro.jpg'),
(7, 2, 'SwiftMobile Spark 4G (64GB)', 'Reliable everyday smartphone with 6.5-inch HD+ display, 5000mAh long-lasting battery, dual SIM 4G VoLTE, and expandable storage.', 11499.00, 18.00, 48, 'images/products/prod-smartphone-lite.jpg'),
(8, 2, 'AirBeat Pro True Wireless Earbuds', 'Compact TWS earbuds with quad-mic environmental noise cancellation, low-latency gaming mode, and 30-hour pocket charging case.', 1799.00, 30.00, 75, 'images/products/prod-earbuds-tws.jpg'),

-- Fashion (3)
(9, 3, 'UrbanWeave Pure Cotton T-Shirt', '100% combed bio-washed cotton crew neck T-shirt in deep navy, breathable 180 GSM fabric tailored for all-day comfort.', 599.00, 20.00, 90, 'images/products/prod-cotton-tshirt.jpg'),
(10, 3, 'ClassicFit Indigo Denim Jacket', 'Timeless slim-fit washed indigo denim trucker jacket with reinforced stitching, metal buttons, and dual chest pockets.', 2199.00, 25.00, 32, 'images/products/prod-denim-jacket.jpg'),
(11, 3, 'CozyThread Fleece Pullover Hoodie', 'Soft brushed fleece pullover hoodie in charcoal grey with adjustable drawstring hood and spacious kangaroo pocket.', 1499.00, 15.00, 45, 'images/products/prod-casual-hoodie.jpg'),
(12, 3, 'Vanguard Tailored Oxford Shirt', 'Crisp white wrinkle-resistant cotton Oxford button-down shirt suitable for office wear, interviews, and smart-casual evenings.', 1299.00, 10.00, 50, 'images/products/prod-formal-shirt.jpg'),

-- Shoes (4)
(13, 4, 'StrideMax Breathable Running Shoes', 'Lightweight engineered mesh running shoes with dual-density EVA cushioned midsole for daily jogging and marathon training.', 2799.00, 30.00, 40, 'images/products/prod-running-shoes.jpg'),
(14, 4, 'StreetCore Classic White Sneakers', 'Minimalist low-top white sneakers crafted with easy-clean vegan leather upper and cushioned memory foam insole.', 1999.00, 20.00, 60, 'images/products/prod-white-sneakers.jpg'),
(15, 4, 'TimberTrail Leather Chelsea Boots', 'Handcrafted full-grain leather Chelsea boots featuring elastic side panels and slip-resistant lugged rubber outsole.', 3899.00, 15.00, 22, 'images/products/prod-leather-boots.jpg'),
(16, 4, 'FlexFit Gym & Cross-Trainers', 'High-stability athletic cross-training shoes with lateral ankle support and high-grip multi-surface rubber outsole.', 2299.00, 25.00, 36, 'images/products/prod-sports-trainers.jpg'),

-- Home and Furniture (5)
(17, 5, 'ErgoComfort Mesh Office Chair', 'High-back ergonomic desk chair with breathable mesh, dynamic lumbar support, 3D armrests, and hydraulic tilt lock.', 7999.00, 22.00, 20, 'images/products/prod-office-chair.jpg'),
(18, 5, 'NordicOak Solid Wood Study Desk', '120cm wide work-from-home wooden desk with matte oak finish, integrated cable grommet, and under-desk storage drawer.', 9499.00, 15.00, 14, 'images/products/prod-study-desk.jpg'),
(19, 5, 'LumiGlow Modern Brass Table Lamp', 'Warm 3000K LED bedside and study table lamp with brushed brass stem, fabric shade, and 3-level touch dimmer.', 1599.00, 20.00, 38, 'images/products/prod-table-lamp.jpg'),
(20, 5, 'BrewMaster Espresso Coffee Maker', '15-bar Italian pump espresso and cappuccino maker with stainless steel steam milk frother and 1.5L removable tank.', 6499.00, 18.00, 16, 'images/products/prod-coffee-maker.jpg'),

-- Beauty (6)
(21, 6, 'GlowPure 15% Vitamin C Face Serum', 'Dermatologically tested brightening serum enriched with 15% L-ascorbic acid, ferulic acid, and hyaluronic acid (30ml).', 649.00, 15.00, 85, 'images/products/prod-vitamin-c-serum.jpg'),
(22, 6, 'VelvetMist Eau De Parfum (100ml)', 'Long-lasting luxury fragrance blending bergamot, jasmine petals, and warm sandalwood notes for day and evening wear.', 1899.00, 25.00, 44, 'images/products/prod-luxury-perfume.jpg'),
(23, 6, 'SilkTouch Velvet Matte Lipstick', 'Highly pigmented non-drying matte lipstick infused with vitamin E and shea butter for 10-hour smudge-proof finish.', 499.00, 10.00, 70, 'images/products/prod-matte-lipstick.jpg'),
(24, 6, 'HydraDew Daily Barrier Moisturizer', 'Lightweight ceramide and niacinamide daily cream with SPF 30 protection for deep 24-hour skin hydration (50g).', 549.00, 20.00, 65, 'images/products/prod-face-moisturizer.jpg'),

-- Accessories (7)
(25, 7, 'PulseTrack AMOLED Smart Watch', '1.43-inch AMOLED always-on display smartwatch with Bluetooth calling, SpO2, heart rate monitor, and 7-day battery.', 3499.00, 35.00, 52, 'images/products/prod-smartwatch.jpg'),
(26, 7, 'NomadGear 30L Laptop Backpack', 'Water-resistant travel and college backpack with padded 16-inch laptop sleeve, anti-theft pocket, and external USB port.', 1499.00, 25.00, 58, 'images/products/prod-backpack.jpg'),
(27, 7, 'SunShield UV400 Polarized Sunglasses', 'Classic aviator polarized sunglasses with 100% UV400 protection, scratch-resistant lenses, and ultra-light alloy frame.', 899.00, 30.00, 64, 'images/products/prod-sunglasses.jpg'),
(28, 7, 'CraftHide RFID Leather Wallet', 'Genuine full-grain leather bi-fold men wallet with RFID blocking shield, 8 card slots, and dual currency compartments.', 799.00, 15.00, 72, 'images/products/prod-leather-wallet.jpg');

-- 5. SAMPLE ORDERS & ORDER ITEMS (for initial Best Sellers & Order History testing)
-- Order 1 (Rahul): SoundPulse ANC Headphones (3749.25) x1 + UrbanWeave T-Shirt (479.20) x2 = 4707.65
INSERT IGNORE INTO orders (order_id, user_id, address_id, total_amount, payment_method, payment_status, order_status) VALUES
(1, 2, 1, 4707.65, 'CASH_ON_DELIVERY', 'PAID', 'DELIVERED'),
(2, 3, 2, 4233.35, 'CASH_ON_DELIVERY', 'PENDING', 'SHIPPED');

INSERT IGNORE INTO order_items (order_item_id, order_id, product_id, quantity, purchase_price) VALUES
(1, 1, 2, 1, 3749.25),
(2, 1, 9, 2, 479.20),
(3, 2, 25, 1, 2274.35),
(4, 2, 13, 1, 1959.30);
