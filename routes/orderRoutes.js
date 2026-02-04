const express = require("express");
const router = express.Router();
const orderController = require("../controllers/orderController");
const authMiddleware = require("../middleware/authMiddleware");
const adminMiddleware = require("../middleware/adminMiddleware");
const emailService = require("../utils/emailService"); // ✅ NEW: Email service
const multer = require("multer");
const fs = require("fs");
const path = require("path");

// Ensure returns directory
const returnDir = "uploads/returns";
if (!fs.existsSync(returnDir)) fs.mkdirSync(returnDir, { recursive: true });

// Multer storage for returns
const returnStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, path.join(process.cwd(), "uploads/returns"))
  },
  filename: (req, file, cb) => {
    const unique = Date.now() + "-" + Math.round(Math.random() * 1e9);
    cb(null, unique + "-" + file.originalname);
  },
});

const uploadReturn = multer({
  storage: returnStorage,
  limits: { fileSize: 5 * 1024 * 1024 } // 5MB limit
}).array("photos", 5); // Allow up to 5 photos

// 🔍 DEBUG ROUTE (public for testing - no auth)
router.get('/:id/debug', async (req, res) => {
  try {
    const order = await Order.findOne({
      where: { id: req.params.id, userId: req.user?.id || null }, // ✅ Optional auth
      include: [{ model: OrderItem, as: "items" }]
    });

    if (!order) {
      return res.status(404).json({ success: false, message: "Order not found" });
    }

    res.json({
      success: true,
      orderId: order.id,
      stockReserved: order.stockReserved,
      paymentStatus: order.paymentStatus,
      items: order.items.map(item => ({
        id: item.id,
        productId: item.productId,
        variant: item.variant,
        variantData: item.variant ? JSON.parse(item.variant) : null,
        quantity: item.quantity
      }))
    });
  } catch (error) {
    console.error("Debug route error:", error);
    res.status(500).json({ success: false, message: error.message });
  }
});

// ✅ NEW: SEND CONFIRMATION EMAIL (User + Admin)
router.post('/send-confirmation-email', authMiddleware, async (req, res) => {
  try {
    const orderData = req.body;

    // Add user info from JWT
    orderData.customerEmail = req.user.email;
    orderData.customerName = orderData.shippingAddress?.name || req.user.name;
    const { orderId, paymentStatus } = req.body;
    orderData.orderId = orderId || req.body.id;
    orderData.paymentStatus = paymentStatus || 'paid'; // Default to paid if not provided

    console.log('📧 Sending confirmation email:', {
      orderId: orderData.orderId,
      customerEmail: orderData.customerEmail,
      paymentStatus: orderData.paymentStatus
    });

    await emailService.sendOrderConfirmation(orderData);

    res.json({
      success: true,
      message: '✅ Confirmation email sent successfully!'
    });
  } catch (error) {
    console.error('❌ Email error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to send email (order still created)',
      error: error.message
    });
  }
});

// 📊 Admin routes (these need auth + admin)
router.get("/admin/stats", authMiddleware, adminMiddleware, orderController.getOrderStats);
router.patch("/:id/status", authMiddleware, adminMiddleware, orderController.updateOrderStatus);
router.patch("/:id/payment-status", authMiddleware, adminMiddleware, orderController.updatePaymentStatus);
router.post("/admin/add-tracking/:id", authMiddleware, adminMiddleware, orderController.addTrackingInfo);

// 👤 User routes - ALL NEED AUTH
router.use(authMiddleware); // ✅ AUTH FOR ALL BELOW

router.post("/", orderController.createOrder);
router.get("/", orderController.getUserOrders);
router.get("/:id", orderController.getOrder);
router.patch("/:id/user-payment", orderController.userPaymentUpdate);
router.get("/:id/tracking", orderController.getTrackingInfo);
router.patch("/:id/cancel", orderController.cancelOrderByUser);
router.post("/:id/return", uploadReturn, orderController.requestReturn);
router.post("/:id/release-stock", orderController.releaseStock);


module.exports = router;
