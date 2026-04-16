// server.js — Boba Management Portal · Express + MySQL2 API
'use strict';

require('dotenv').config();
const express = require('express');
const path    = require('path');
const pool    = require('./db');

const app  = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

const asyncHandler = fn => (req, res, next) =>
  Promise.resolve(fn(req, res, next)).catch(next);

app.get('/api/stats', asyncHandler(async (_req, res) => {
  const [[orderRow]] = await pool.query('SELECT COUNT(*) AS totalOrders, COALESCE(SUM(total_amount), 0) AS totalRevenue FROM ORDERS');
  const [[stockRow]] = await pool.query('SELECT COUNT(*) AS lowStockItems FROM INVENTORY WHERE stock_quantity < 50');
  const [[ratingRow]] = await pool.query('SELECT ROUND(AVG(rating), 1) AS avgRating, COUNT(*) AS reviewCount FROM FEEDBACK');

  res.json({
    totalOrders:   orderRow.totalOrders,
    totalRevenue:  parseFloat(orderRow.totalRevenue),
    lowStockItems: stockRow.lowStockItems,
    avgRating:     parseFloat(ratingRow.avgRating) || 0,
    reviewCount:   ratingRow.reviewCount,
  });
}));

// UPDATED: Now joins the CATEGORY table
app.get('/api/products', asyncHandler(async (_req, res) => {
  const [rows] = await pool.query(`
    SELECT P.product_id, P.p_name, C.c_name AS category, P.base_price 
    FROM PRODUCT P
    JOIN CATEGORY C ON P.category_id = C.category_id
    ORDER BY P.p_name
  `);
  res.json(rows);
}));

app.get('/api/franchises', asyncHandler(async (_req, res) => {
  const [rows] = await pool.query('SELECT franchise_id, location FROM FRANCHISE ORDER BY franchise_id');
  res.json(rows);
}));

app.get('/api/offers', asyncHandler(async (_req, res) => {
  const [rows] = await pool.query('SELECT offer_id, offer_name, discount_percent FROM OFFER WHERE valid_to >= CURDATE() ORDER BY discount_percent ASC');
  res.json(rows);
}));

// UPDATED: Now calculates gross_revenue based on OI.price_at_purchase
app.get('/api/revenue', asyncHandler(async (_req, res) => {
  const [rows] = await pool.query(`
    SELECT
      F.franchise_id,
      F.location                                 AS franchise_location,
      COUNT(DISTINCT O.order_id)                 AS total_orders,
      SUM(OI.oi_quantity * OI.price_at_purchase) AS gross_revenue,
      SUM(O.total_amount)                        AS net_revenue_after_discounts
    FROM FRANCHISE F
    JOIN ORDERS      O  ON O.franchise_id = F.franchise_id
    JOIN ORDER_ITEMS OI ON OI.order_id    = O.order_id
    GROUP BY F.franchise_id, F.location
    ORDER BY net_revenue_after_discounts DESC
  `);
  const result = rows.map(r => ({
    ...r,
    gross_revenue: parseFloat(r.gross_revenue),
    net_revenue_after_discounts: parseFloat(r.net_revenue_after_discounts),
  }));
  res.json(result);
}));

app.get('/api/inventory/low-stock', asyncHandler(async (_req, res) => {
  const [rows] = await pool.query(`
    SELECT
      F.location        AS franchise_location,
      I.i_name          AS ingredient_name,
      I.unit,
      IV.stock_quantity AS current_stock,
      CASE
        WHEN IV.stock_quantity < 10 THEN 'CRITICAL'
        WHEN IV.stock_quantity < 30 THEN 'LOW'
        ELSE 'REORDER SOON'
      END               AS stock_status
    FROM INVENTORY IV
    JOIN FRANCHISE   F ON F.franchise_id  = IV.franchise_id
    JOIN INGREDIENT  I ON I.ingredient_id = IV.ingredient_id
    WHERE IV.stock_quantity < 50
    ORDER BY IV.stock_quantity ASC
  `);
  res.json(rows.map(r => ({ ...r, current_stock: parseFloat(r.current_stock) })));
}));

app.get('/api/feedback/summary', asyncHandler(async (_req, res) => {
  const [rows] = await pool.query(`
    SELECT
      F.franchise_id,
      F.location                       AS franchise_location,
      COUNT(FB.feedback_id)            AS total_feedback,
      ROUND(AVG(FB.rating), 2)         AS avg_rating,
      MIN(FB.rating)                   AS min_rating,
      MAX(FB.rating)                   AS max_rating
    FROM FRANCHISE F
    LEFT JOIN FEEDBACK FB ON FB.franchise_id = F.franchise_id
    GROUP BY F.franchise_id, F.location
    ORDER BY avg_rating DESC
  `);
  res.json(rows.map(r => ({ ...r, avg_rating: parseFloat(r.avg_rating) || 0 })));
}));

app.get('/api/orders/recent', asyncHandler(async (_req, res) => {
  const [rows] = await pool.query(`
    SELECT O.order_id, C.c_name AS customer_name, F.location AS franchise_location, O.total_amount, O.payment_method, O.order_time
    FROM ORDERS O
    JOIN CUSTOMER C ON C.customer_id = O.customer_id
    JOIN FRANCHISE F ON F.franchise_id = O.franchise_id
    ORDER BY O.order_time DESC
    LIMIT 10
  `);
  res.json(rows.map(r => ({ ...r, total_amount: parseFloat(r.total_amount) })));
}));

// UPDATED: Now uses CATEGORY join and OI.price_at_purchase
app.get('/api/products/top', asyncHandler(async (_req, res) => {
  const [rows] = await pool.query(`
    SELECT
      P.p_name,
      C.c_name                                    AS category,
      SUM(OI.oi_quantity)                         AS total_units_sold,
      SUM(OI.oi_quantity * OI.price_at_purchase)  AS total_revenue
    FROM PRODUCT P
    JOIN CATEGORY C ON C.category_id = P.category_id
    JOIN ORDER_ITEMS OI ON OI.product_id = P.product_id
    GROUP BY P.product_id, P.p_name, C.c_name
    ORDER BY total_units_sold DESC
  `);
  res.json(rows.map(r => ({ ...r, total_revenue: parseFloat(r.total_revenue) })));
}));

app.post('/api/orders', asyncHandler(async (req, res) => {
  const { customerName, customerPhone, franchiseId, paymentMethod, offerId = null, discountPercent = 0, items = [] } = req.body;

  if (!customerName?.trim() || !customerPhone?.trim() || !franchiseId || !paymentMethod?.trim() || !items.length) {
    return res.status(400).json({ error: 'Missing required order fields' });
  }

  const productIds = items.map(i => i.productId);
  const [products] = await pool.query('SELECT product_id, base_price FROM PRODUCT WHERE product_id IN (?)', [productIds]);
  const priceMap = Object.fromEntries(products.map(p => [p.product_id, parseFloat(p.base_price)]));

  for (const item of items) {
    if (!priceMap[item.productId]) return res.status(400).json({ error: `Unknown product_id: ${item.productId}` });
  }

  const subtotal    = items.reduce((sum, i) => sum + priceMap[i.productId] * i.quantity, 0);
  const discountAmt = Math.round(subtotal * (discountPercent / 100));
  const totalAmount = subtotal - discountAmt;

  let customerId;
  const [[existing]] = await pool.query('SELECT customer_id FROM CUSTOMER WHERE c_phone = ?', [customerPhone.trim()]);
  if (existing) {
    customerId = existing.customer_id;
  } else {
    const guestEmail = `guest_${customerPhone.trim()}@boba.local`;
    const [insertResult] = await pool.query('INSERT INTO CUSTOMER (c_name, c_phone, email) VALUES (?, ?, ?)', [customerName.trim(), customerPhone.trim(), guestEmail]);
    customerId = insertResult.insertId;
  }

  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();

    const [orderResult] = await conn.query(
      `INSERT INTO ORDERS (customer_id, franchise_id, offer_id, order_time, total_amount, payment_method) VALUES (?, ?, ?, NOW(), ?, ?)`,
      [customerId, franchiseId, offerId || null, totalAmount.toFixed(2), paymentMethod]
    );
    const orderId = orderResult.insertId;

    // UPDATED: Now inserts the locked-in price_at_purchase directly into ORDER_ITEMS
    const itemRows = items.map(i => [orderId, i.productId, i.quantity, priceMap[i.productId]]);
    await conn.query(
      'INSERT INTO ORDER_ITEMS (order_id, product_id, oi_quantity, price_at_purchase) VALUES ?',
      [itemRows]
    );

    await conn.commit();
    res.status(201).json({ success: true, orderId, orderNumber: `#${1000 + orderId}`, customerId, subtotal, discountAmt, totalAmount });
  } catch (err) {
    await conn.rollback();
    throw err;
  } finally {
    conn.release();
  }
}));

app.get(/.*/, (_req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'boba_portal.html'));
});

// eslint-disable-next-line no-unused-vars
app.use((err, _req, res, _next) => {
  console.error('API error:', err);
  res.status(500).json({ error: 'Internal server error', detail: err.message });
});

app.listen(PORT, () => {
  console.log(`🧋  Boba Portal running → http://localhost:${PORT}`);
});