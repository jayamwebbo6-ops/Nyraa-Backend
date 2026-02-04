const Order = require("../models/Order")
const OrderItem = require("../models/OrderItem")
const OrderStatusHistory = require("../models/OrderStatusHistory")
const Product = require("../models/Product")
const User = require("../models/User")
const { Op, QueryTypes } = require("sequelize")  // ✅ FIXED: Added QueryTypes
const sequelize = require("../config/db")
const TEN_MINUTES = 10 * 60 * 1000;

const logger = require("../utils/logger");



// Generate unique order number
const generateOrderNumber = () => {
  const timestamp = Date.now().toString()
  const random = Math.floor(Math.random() * 1000)
    .toString()
    .padStart(3, "0")
  return `NYR-${timestamp.slice(-6)}${random}`
}


// Helper function to normalize address format - FIXED for your case
const normalizeAddress = (address) => {
  if (!address) {
    throw new Error('Shipping address is required');
  }

  let addressObj = address;

  // If it's a string, try to parse it
  if (typeof address === 'string') {
    try {
      addressObj = JSON.parse(address);
    } catch (error) {
      throw new Error('Invalid address format');
    }
  }

  // If it's an Address model instance (with id, createdAt, etc.), extract only shipping fields
  if (addressObj && typeof addressObj === 'object') {
    // Validate required fields
    const required = ['name', 'street', 'city', 'state', 'zip', 'phone'];
    for (const field of required) {
      if (!addressObj[field] || addressObj[field].toString().trim() === '') {
        throw new Error(`Address field '${field}' is required`);
      }
    }

    // Return only the shipping-relevant fields (exclude id, userId, createdAt, updatedAt)
    return {
      name: addressObj.name.toString().trim(),
      street: addressObj.street.toString().trim(),
      city: addressObj.city.toString().trim(),
      state: addressObj.state.toString().trim(),
      zip: addressObj.zip.toString().trim(),
      country: addressObj.country || 'India',
      phone: addressObj.phone.toString().trim(),
      type: addressObj.type || 'home'
    };
  }

  throw new Error('Invalid address format');
}

// Create new order
const COUPONS = {
  'SAVE10': 0.10,
  'SAVE20': 0.20,
  'WELCOME': 0.15,
  'FIRST': 0.25
};

// Create new order
exports.createOrder = async (req, res) => {
  const transaction = await sequelize.transaction()

  try {
    const { items, paymentMethod, shippingAddress, couponCode } = req.body
    const userId = req.user.id

    if (!items?.length) {
      await transaction.rollback();
      return res.status(400).json({ success: false, message: "No items" })
    }

    const normalizedAddress = normalizeAddress(shippingAddress)

    // STEP 1: VALIDATE STOCK & CALCULATE PRICES
    const productIds = items.map(item => Number(item.productId))
    const products = await Product.findAll({
      where: { id: { [Op.in]: productIds } },
      transaction,
      raw: true
    })

    const productMap = new Map(products.map(p => [p.id, p]))
    const stockIssues = []
    let calculatedSubtotal = 0;
    const verifiedItems = [];

    for (const item of items) {
      const product = productMap.get(Number(item.productId))
      if (!product) {
        stockIssues.push(`Product ${item.productId} not found`)
        continue
      }

      let variants = JSON.parse(product.variants || '[]')
      const variantMatch = variants.find(v =>
        String(v.color).trim() === String(item.color).trim() &&
        String(v.size).trim() === String(item.size).trim()
      )

      if (!variantMatch) {
        stockIssues.push(`Variant ${item.color}/${item.size} not found available for ${product.name}`);
        continue;
      }

      if ((variantMatch.quantity || 0) < Number(item.quantity)) {
        stockIssues.push(`Insufficient ${item.color}/${item.size} stock for ${product.name}`)
      }

      // 💰 SECURE PRICE CALCULATION
      // Priority: Variant Price -> Product Price -> 0
      const realPrice = Number(variantMatch.price || product.price || 0);
      calculatedSubtotal += realPrice * Number(item.quantity);

      verifiedItems.push({
        ...item,
        verifiedPrice: realPrice
      });
    }

    if (stockIssues.length) {
      console.log("❌ STOCK ISSUES:", stockIssues);
      await transaction.rollback()
      return res.status(400).json({ success: false, message: "Insufficient stock", details: stockIssues })
    }

    // 🧮 RE-CALCULATE TOTALS (Server-Side Authority)
    const calculatedShipping = calculatedSubtotal > 500 ? 0 : 50;
    const calculatedTax = calculatedSubtotal * 0.08;

    let calculatedDiscount = 0;
    if (couponCode && COUPONS[couponCode.toUpperCase()]) {
      calculatedDiscount = calculatedSubtotal * COUPONS[couponCode.toUpperCase()];
    }

    const calculatedTotal = calculatedSubtotal + calculatedShipping + calculatedTax - calculatedDiscount;

    // STEP 2: CREATE ORDER with TRUSTED values
    const orderNumber = generateOrderNumber()
    const order = await Order.create({
      orderNumber,
      userId,
      status: "pending",
      subtotal: Number(calculatedSubtotal.toFixed(2)),
      shipping: Number(calculatedShipping.toFixed(2)),
      tax: Number(calculatedTax.toFixed(2)),
      discount: Number(calculatedDiscount.toFixed(2)),
      total: Number(calculatedTotal.toFixed(2)),
      paymentMethod: paymentMethod || "creditCard",
      paymentStatus: "pending",
      shippingAddress: normalizedAddress,
      orderDate: new Date(),
      stockReserved: true,
      expiresAt: new Date(Date.now() + TEN_MINUTES),
      couponCode: couponCode || null
    }, { transaction })

    // STEP 3: RESERVE STOCK + CREATE ITEMS
    for (const item of verifiedItems) {
      const product = await Product.findByPk(item.productId, {
        transaction,
        raw: false
      })

      if (product) {
        let variants = JSON.parse(product.variants || '[]')
        const variantIndex = variants.findIndex(v =>
          v.color === item.color && v.size === item.size
        )

        if (variantIndex !== -1) {
          variants[variantIndex].quantity -= Number(item.quantity)
          await product.update({ variants }, { transaction })
        }

        await OrderItem.create({
          orderId: order.id,
          productId: item.productId,
          productName: item.name, // Trust name from frontend or ideally fetch from DB too, but price is key
          productImage: item.image,
          quantity: item.quantity,
          price: Number(item.verifiedPrice), // ✅ USE VERIFIED PRICE
          variant: JSON.stringify({ color: item.color, size: item.size })
        }, { transaction })
      }
    }

    // ✅ UPDATE USER STATS
    await User.increment('totalOrders', { by: 1, where: { id: userId }, transaction })
    await User.update({ lastOrderDate: new Date() }, { where: { id: userId }, transaction })

    await transaction.commit()
    res.status(201).json({ success: true, message: "Order created", orderId: order.id })

  } catch (error) {
    if (transaction) await transaction.rollback(); // Safe rollback
    console.error("💥 CREATE ORDER ERROR:", error)
    res.status(500).json({ success: false, message: "Server error" })
  }
}





// Get user orders (Updated to support admin access)
exports.getUserOrders = async (req, res) => {
  try {
    const { page = 1, limit = 10, status, startDate, endDate } = req.query

    // Build where clause based on user type
    const whereClause = {}

    // If it's a regular user, only show their orders
    if (req.userType === "user") {
      whereClause.userId = req.user.id
    }

    // Add status filter if provided
    if (status && status !== "all") {
      whereClause.status = status
    }

    // Add date filter if provided
    if (startDate && endDate) {
      whereClause.orderDate = {
        [Op.between]: [new Date(startDate), new Date(endDate)],
      }
    }

    const orders = await Order.findAndCountAll({
      where: whereClause,
      include: [
        {
          model: OrderItem,
          as: "items",
          include: [
            {
              model: Product,
              as: "product",
              attributes: ["id", "name", "slug", "images"],
              required: false, // LEFT JOIN to handle missing products
            },
          ],
        },
        {
          model: User,
          as: "user",
          attributes: ["id", "name", "email", "phone"],
          required: true,
        },
        {
          model: OrderStatusHistory,
          as: "statusHistory",
          required: false,
        },
      ],
      order: [
        ["createdAt", "DESC"],
        [{ model: OrderStatusHistory, as: "statusHistory" }, "changedAt", "ASC"]
      ],
      limit: Number.parseInt(limit),
      offset: (Number.parseInt(page) - 1) * Number.parseInt(limit),
    })

    res.json({
      success: true,
      orders: orders.rows,
      pagination: {
        total: orders.count,
        page: Number.parseInt(page),
        limit: Number.parseInt(limit),
        totalPages: Math.ceil(orders.count / Number.parseInt(limit)),
      },
    })
  } catch (error) {
    console.error("Error fetching orders:", error)
    res.status(500).json({
      success: false,
      message: "Failed to fetch orders",
      error: error.message,
    })
  }
}

// Get single order (Updated to support admin access)
exports.getOrder = async (req, res) => {
  try {
    const { id } = req.params

    // Build where clause based on user type
    const whereClause = { id }

    // If it's a regular user, only allow access to their own orders
    if (req.userType === "user") {
      whereClause.userId = req.user.id
    }

    const order = await Order.findOne({
      where: whereClause,
      include: [
        {
          model: OrderItem,
          as: "items",
          include: [
            {
              model: Product,
              as: "product",
              attributes: ["id", "name", "slug", "images"],
              required: false, // LEFT JOIN to handle missing products
            },
          ],
        },
        {
          model: OrderStatusHistory,
          as: "statusHistory",
        },
        {
          model: User,
          as: "user",
          attributes: ["id", "name", "email", "phone"],
        },
      ],
      order: [[{ model: OrderStatusHistory, as: "statusHistory" }, "changedAt", "ASC"]],
    })

    if (!order) {
      return res.status(404).json({
        success: false,
        message: "Order not found",
      })
    }

    console.log('Retrieved order address:', order.shippingAddress); // Debug log

    res.json({
      success: true,
      order,
    })
  } catch (error) {
    console.error("Error fetching order:", error)
    res.status(500).json({
      success: false,
      message: "Failed to fetch order",
      error: error.message,
    })
  }
}

// Update order status (Admin only)
exports.updateOrderStatus = async (req, res) => {
  // Security handled by adminMiddleware

  const transaction = await sequelize.transaction();

  try {
    const { id } = req.params;
    const { status, comment, trackingNumber, trackingLink } = req.body;

    const changedBy =
      req.user.username || req.user.name || req.user.email;

    const order = await Order.findByPk(id);
    if (!order) {
      await transaction.rollback();
      return res.status(404).json({
        success: false,
        message: "Order not found",
      });
    }

    const updateData = { status };
    if (trackingNumber) updateData.trackingNumber = trackingNumber;
    if (trackingLink) updateData.trackingLink = trackingLink;
    if (status === "delivered") {
      updateData.deliveryDate = new Date();
      // 🚩 If we are cancelling a return request (moving from return_requested to delivered)
      if (order.status === "return_requested") {
        updateData.isReturnDenied = true;
      }
    }

    await order.update(updateData, { transaction });

    await OrderStatusHistory.create(
      {
        orderId: order.id,
        status,
        comment: comment || `Status updated to ${status}`,
        changedBy,
        changedAt: new Date(),
      },
      { transaction }
    );

    await transaction.commit();

    const updatedOrder = await Order.findByPk(order.id, {
      include: [
        { model: OrderItem, as: "items" },
        {
          model: User,
          as: "user",
          attributes: ["id", "name", "email", "phone"],
        },
        {
          model: OrderStatusHistory,
          as: "statusHistory",
          order: [["changedAt", "ASC"]],
        },
      ],
    });

    res.json({
      success: true,
      message: "Order status updated successfully",
      order: updatedOrder,
    });
  } catch (error) {
    await transaction.rollback();
    console.error("Error updating order status:", error);
    res.status(500).json({
      success: false,
      message: "Failed to update order status",
      error: error.message,
    });
  }
};


// Get order statistics (Admin only)
exports.getOrderStats = async (req, res) => {
  if (req.userType !== "admin") {
    return res.status(403).json({
      success: false,
      message: "Admin privileges required",
    });
  }
  try {
    const { startDate, endDate } = req.query

    let dateFilter = {}
    if (startDate && endDate) {
      dateFilter = {
        orderDate: {
          [Op.between]: [new Date(startDate), new Date(endDate)],
        },
      }
    }

    const stats = await Order.findAll({
      where: dateFilter,
      attributes: [
        "status",
        [sequelize.fn("COUNT", sequelize.col("id")), "count"],
        [sequelize.fn("SUM", sequelize.col("total")), "totalAmount"],
      ],
      group: ["status"],
    })

    const totalOrders = await Order.count({ where: dateFilter })
    const totalRevenue = await Order.sum("total", { where: dateFilter })

    res.json({
      success: true,
      stats: {
        totalOrders,
        totalRevenue: totalRevenue || 0,
        statusBreakdown: stats,
      },
    })
  } catch (error) {
    console.error("Error fetching order stats:", error)
    res.status(500).json({
      success: false,
      message: "Failed to fetch order statistics",
      error: error.message,
    })
  }
}
// ================= ADMIN UPDATES PAYMENT STATUS =================

// ================= ADMIN ONLY - UPDATE PAYMENT STATUS =================
// ================= ADMIN ONLY - UPDATE PAYMENT STATUS =================
// ================= ADMIN ONLY - UPDATE PAYMENT STATUS =================
exports.updatePaymentStatus = async (req, res) => {
  if (req.userType !== "admin") {
    return res.status(403).json({ success: false, message: "Admin required" })
  }

  const transaction = await sequelize.transaction()

  try {
    const { id } = req.params
    const { paymentStatus } = req.body

    if (!['paid', 'failed', 'refunded'].includes(paymentStatus)) {
      return res.status(400).json({ success: false, message: "Invalid status" })
    }

    const order = await Order.findByPk(id, {
      include: [{ model: OrderItem, as: "items" }],
      transaction
    })

    if (!order) {
      return res.status(404).json({ success: false, message: "Order not found" })
    }

    if (paymentStatus === 'paid') {
      await order.update({
        paymentStatus: 'paid',
        status: 'processing',
        stockReserved: false,
        expiresAt: null
      }, { transaction })

      // ✅ INCREMENT USER SPEND (Admin Action)
      if (order.userId) {
        await User.increment('totalSpent', {
          by: Number(order.total),
          where: { id: order.userId },
          transaction
        })
      }
    } else {
      // Failed/refunded: Let cron handle restoration
      await order.update({ paymentStatus }, { transaction })
    }

    await transaction.commit()
    res.json({ success: true, message: "Payment status updated" })

  } catch (error) {
    await transaction.rollback()
    console.error("💥 ADMIN PAYMENT ERROR:", error)
    res.status(500).json({ success: false, message: "Server error" })
  }
}

// 10 minutes in milliseconds

exports.userPaymentUpdate = async (req, res) => {
  const transaction = await sequelize.transaction()

  try {
    const { id } = req.params
    const { paymentStatus } = req.body

    // ✅ ONLY paid/failed allowed
    if (!['paid', 'failed'].includes(paymentStatus)) {
      return res.status(400).json({ success: false, message: "Invalid status" })
    }

    // ✅ Fetch the order from DB first
    const order = await Order.findOne({
      where: { id, userId: req.user.id },
      include: [{ model: OrderItem, as: "items" }],
      transaction
    })

    if (!order) {
      await transaction.rollback()
      return res.status(404).json({ success: false, message: "Order not found" })
    }

    // ✅ Check if payment is already completed
    if (order.paymentStatus === 'paid') {
      await transaction.rollback()
      return res.status(400).json({
        success: false,
        message: "Payment already completed"
      })
    }

    // ✅ Check if order expired
    if (order.expiresAt && new Date() > order.expiresAt) {
      await transaction.rollback()
      return res.status(400).json({
        success: false,
        message: "Order expired. Please reorder."
      })
    }

    // ✅ Update payment and order status
    if (paymentStatus === 'paid') {
      await order.update({
        paymentStatus: 'paid',
        status: 'processing',
        stockReserved: false,
        expiresAt: null
      }, { transaction })

      // ✅ INCREMENT TOTAL SPENT
      await User.increment('totalSpent', {
        by: Number(order.total),
        where: { id: req.user.id },
        transaction
      })
    } else {
      // Payment failed: let cron handle stock restore
      await order.update({ paymentStatus }, { transaction })
    }

    await transaction.commit()

    res.json({
      success: true,
      message: `Payment ${paymentStatus}`,
      orderId: order.id
    })

  } catch (error) {
    await transaction.rollback()
    console.error("💥 PAYMENT UPDATE ERROR:", error)
    res.status(500).json({ success: false, message: "Server error" })
  }
}


// Add this to your controller for frontend auto-calls
exports.releaseStock = async (req, res) => {
  const transaction = await sequelize.transaction()

  try {
    const { id } = req.params

    const order = await Order.findOne({
      where: { id, userId: req.user.id },
      include: [{ model: OrderItem, as: "items" }],
      transaction
    })

    if (!order) {
      await transaction.rollback()
      return res.status(404).json({
        success: false,
        message: "Order not found"
      })
    }

    if (!order.stockReserved || order.paymentStatus === 'paid') {
      await transaction.rollback()
      return res.status(400).json({
        success: false,
        message: "No active reservation found"
      })
    }

    // ⏱ Prevent double restore after expiry
    if (order.expiresAt && new Date() > order.expiresAt) {
      await transaction.rollback()
      return res.status(400).json({
        success: false,
        message: "Reservation already expired"
      })
    }

    // ✅ Restore variant stock
    await restoreVariantStock(order.items, transaction)

    // ✅ Update order
    await order.update({
      status: 'cancelled',
      paymentStatus: 'failed',
      stockReserved: false,
      expiresAt: null
    }, { transaction })

    await transaction.commit()

    res.json({
      success: true,
      message: '✅ Stock released back to inventory'
    })

  } catch (error) {
    await transaction.rollback()
    console.error("Release stock error:", error)
    res.status(500).json({
      success: false,
      message: "Server error"
    })
  }
}






// Add these TWO methods to your existing orderController.js

// 🔍 Get tracking info for shipped orders only
exports.getTrackingInfo = async (req, res) => {
  try {
    const { id } = req.params;

    // User can only access their own orders
    const whereClause = { id };
    if (req.userType === "user") {
      whereClause.userId = req.user.id;
    }

    const order = await Order.findOne({
      where: whereClause,
      attributes: ['id', 'status', 'trackingNumber', 'trackingLink', 'carrier', 'orderDate', 'deliveryDate']
    });

    if (!order) {
      return res.status(404).json({
        success: false,
        message: "Order not found"
      });
    }

    // Only shipped/delivered orders show tracking
    const shippedStatuses = ['shipped', 'out-for-delivery', 'delivered'];
    if (!shippedStatuses.includes(order.status)) {
      return res.status(400).json({
        success: false,
        message: "Tracking available only after order is shipped",
        currentStatus: order.status,
        hasTracking: false
      });
    }

    res.json({
      success: true,
      order: {
        id: order.id,
        status: order.status,
        trackingNumber: order.trackingNumber || null,
        trackingUrl: order.trackingLink || null, // Your field name
        carrier: order.carrier || 'shiprocket',
        allowEdit: false, // Users can't edit
        hasTracking: true,
        orderDate: order.orderDate
      }
    });
  } catch (error) {
    console.error("Tracking info error:", error);
    res.status(500).json({
      success: false,
      message: "Server error fetching tracking info"
    });
  }
};

// 🛒 Admin: Add tracking info to shipped order
exports.addTrackingInfo = async (req, res) => {
  if (req.userType !== "admin") {
    return res.status(403).json({
      success: false,
      message: "Admin privileges required",
    });
  }
  const transaction = await sequelize.transaction();

  try {
    const { id } = req.params;
    const { trackingNumber, trackingLink, carrier } = req.body;

    if (!trackingNumber || !trackingLink) {
      return res.status(400).json({
        success: false,
        message: "Tracking number and link required"
      });
    }

    const order = await Order.findByPk(id);
    if (!order) {
      await transaction.rollback();
      return res.status(404).json({
        success: false,
        message: "Order not found"
      });
    }

    // Update order with tracking info
    await order.update({
      status: 'shipped',
      trackingNumber,
      trackingLink,
      carrier: carrier || 'shiprocket'
    }, { transaction });

    // Add status history
    await OrderStatusHistory.create({
      orderId: id,
      status: 'shipped',
      comment: `Tracking added: ${trackingNumber}`,
      changedBy: req.user.username || req.user.email,
      changedAt: new Date()
    }, { transaction });

    await transaction.commit();

    res.json({
      success: true,
      message: "✅ Tracking added successfully",
      order
    });
  } catch (error) {
    await transaction.rollback();
    console.error("Add tracking error:", error);
    res.status(500).json({
      success: false,
      message: "Failed to add tracking info"
    });
  }
};



const cancelOrderByUser = async (req, res) => {
  console.log(
    `🛒 User ${req.user.id} is cancelling order ${req.params.id}`
  );

  const transaction = await sequelize.transaction();

  try {
    const order = await Order.findByPk(req.params.id, {
      include: [{ model: OrderItem, as: "items" }],
    });

    if (!order) {
      await transaction.rollback();
      return res.status(404).json({ message: "Order not found" });
    }

    // 🔒 Ensure user owns the order
    if (order.userId !== req.user.id) {
      await transaction.rollback();
      return res.status(403).json({ message: "Unauthorized" });
    }

    // ❌ Block cancel after shipped
    if (!["pending", "processing"].includes(order.status)) {
      await transaction.rollback();
      return res.status(400).json({
        message: "Order cannot be cancelled at this stage",
      });
    }

    // 🔄 Restore product stock
    for (const item of order.items) {
      await restoreVariantStock(order.items, transaction)
    }

    // ✅ Update order
    await order.update({
      status: "cancelled",
      cancelledAt: new Date(),
      cancelReason: "Cancelled by customer",
      stockReserved: false,
      paymentStatus: "failed"
    }, { transaction })

    // 📝 Status history
    await OrderStatusHistory.create(
      {
        orderId: order.id,
        status: "cancelled",
        comment: "Cancelled by customer",
        changedBy: req.user.email,
        changedAt: new Date(),
      },
      { transaction }
    );

    await transaction.commit();

    res.json({
      success: true,  // ✅ ADD THIS LINE
      message: "Order cancelled successfully",
      order,
    });

  } catch (error) {
    await transaction.rollback();
    console.error("Cancel order error:", error);
    res.status(500).json({
      success: false,
      message: "Failed to cancel order",
    });
  }
};
exports.cancelOrderByUser = cancelOrderByUser;
// Add this to your controller or separate cron file
exports.cleanupExpiredReservations = async () => {
  const transaction = await sequelize.transaction();

  try {
    const now = new Date();
    logger.info('🕒 Checking for expired orders at (UTC): %s', now.toISOString());


    const expiredOrders = await Order.findAll({
      where: {
        stockReserved: true,
        expiresAt: { [Op.lt]: new Date() },
      },
      include: [{ model: OrderItem, as: 'items' }]
    });

    console.log('Orders found for cleanup:', expiredOrders.map(o => ({
      id: o.id,
      orderNumber: o.orderNumber,
      expiresAt: o.expiresAt
    })));

    logger.info('🧹 Expired orders found: %d', expiredOrders.length);

    for (const order of expiredOrders) {
      if (order.items && order.items.length > 0) {
        await restoreVariantStock(order.items, transaction);
      }

      await order.update({
        status: 'cancelled',
        paymentStatus: 'failed',
        stockReserved: false,
        expiresAt: null
      }, { transaction });

      logger.info('🧹 Cleaned expired reservation: Order ID %d', order.id);
    }

    await transaction.commit();
    logger.info('✅ Cleanup finished. Total cleaned: %d', expiredOrders.length);

  } catch (error) {
    await transaction.rollback();
    logger.error('🧹 Cleanup error: %o', error);
  }
};


const restoreVariantStock = async (items, transaction) => {
  for (const item of items) {
    const product = await Product.findByPk(item.productId, { transaction });
    if (!product) continue;

    const variants = JSON.parse(product.variants || '[]');
    const variantData = JSON.parse(item.variant || '{}');

    // ✅ FIX 1: Handle missing variant data
    const targetColor = variantData.color || null;
    const targetSize = variantData.size || null;

    // ✅ FIX 2: Flexible matching (handles null/undefined)
    let index = variants.findIndex(v =>
      (!targetColor || v.color === targetColor) &&
      (!targetSize || v.size === targetSize)
    );

    // ✅ FIX 3: Fallback to first variant if no match
    if (index === -1 && variants.length > 0) {
      index = 0;
      console.log(`⚠️ No variant match, restoring to first variant: ${variants[0].color}/${variants[0].size}`);
    }

    if (index !== -1 && variants[index]) {
      console.log(`🔄 Restoring ${item.quantity} to ${product.name} [${variants[index].color}/${variants[index].size}]`);
      variants[index].quantity += Number(item.quantity);

      // ✅ CRITICAL FIX: Use 'variants' NOT 'variantsArray'
      await product.update({
        variants: variants  // Direct array assignment, Sequelize handles JSON
      }, { transaction });

      console.log('✅ Stock restored:', variants[index]);
    } else {
      console.log(`❌ NO VARIANTS for ${product.name}`);
    }
  }
};









// Request Return (Customer)
exports.requestReturn = async (req, res) => {
  try {
    const { id } = req.params;
    const { reason, comments } = req.body;
    const userId = req.user.id;

    const order = await Order.findOne({
      where: { id, userId }
    });

    if (!order) {
      return res.status(404).json({ success: false, message: "Order not found" });
    }

    if (order.status.toLowerCase() !== "delivered") {
      return res.status(400).json({ success: false, message: "Only delivered orders can be returned" });
    }

    if (order.isReturnDenied) {
      return res.status(400).json({ success: false, message: "A return for this order has already been processed or denied." });
    }

    if (!order.deliveryDate) {
      return res.status(400).json({ success: false, message: "Delivery date not found" });
    }

    const deliveryDate = new Date(order.deliveryDate);
    const currentDate = new Date();
    const daysSinceDelivery = (currentDate - deliveryDate) / (1000 * 60 * 60 * 24);

    if (daysSinceDelivery > 10) {
      return res.status(400).json({ success: false, message: "Return period has expired (10 days)" });
    }

    if (!req.files || req.files.length === 0) {
      return res.status(400).json({ success: false, message: "At least one photo is required for return" });
    }

    const photoPaths = req.files.map(file => `uploads/returns/${file.filename}`);

    await order.update({
      status: "return_requested",
      returnReason: reason,
      returnComments: comments || 'None',
      returnPhotos: photoPaths
    });

    await OrderStatusHistory.create({
      orderId: order.id,
      status: "return_requested",
      comment: `Return requested. Reason: ${reason}. Comments: ${comments || 'None'}`,
      changedBy: req.user.email,
      changedAt: new Date()
    });

    res.json({ success: true, message: "Return request submitted successfully" });
  } catch (error) {
    console.error("Return request error:", error);
    res.status(500).json({ success: false, message: "Failed to submit return request" });
  }
};

module.exports = exports
