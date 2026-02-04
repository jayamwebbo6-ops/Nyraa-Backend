const cron = require("node-cron")
const { Op } = require("sequelize")

const Order = require("../models/Order")
const OrderItem = require("../models/OrderItem")
const Product = require("../models/Product")

console.log("🕒 Order expiry job started")

// Runs every 1 minute
cron.schedule("*/1 * * * *", async () => {
  try {
    const expiredOrders = await Order.findAll({
      where: {
        paymentStatus: "pending",
        stockReserved: true,
        expiresAt: { [Op.lt]: new Date() },
      },
      include: [{ model: OrderItem, as: "items" }],
    })

    if (expiredOrders.length > 0) {
      // Need access to io. Since it's a job, we might not have 'app' easily. 
      // However, we can require 'server.js' IF it exports 'io', OR we can pass it. 
      // Circular dependency risk if we require server.js here.
      // Better approach: server.js requires this file. We can export a function that accepts io, or just skip io here for now 
      // OR assume 'global.io' if we set it (we didn't). 
      // Actually server.js line 159 exports { app, io }. 
      // But requiring server.js inside a job required by server.js is a cycle.
      // Let's use a workaround: 'app.get("io")' isn't available without 'req'. 
      // We'll skip io emit here for now OR rely on the frontend polling/refetching, OR use a simple global if desperately needed.
      // For minimal risk, I will SKIP socket emit in the job for now, as it only runs every minute. 
      // Frontend will update on next refresh.
      // Note: To do it right, I would restructure the app, but I want to avoid massive changes.
    }

    for (const order of expiredOrders) {
      for (const item of order.items) {
        const product = await Product.findByPk(item.productId)

        if (product) {
          const currentReserved = product.reservedStock || {};
          delete currentReserved[order.id]; // Remove this order's reservation

          // Note: Sequelize often needs to know JSON changed
          product.reservedStock = currentReserved;
          product.changed('reservedStock', true);

          await product.save();
        }
      }

      order.status = "cancelled"
      order.paymentStatus = "failed"
      order.stockReserved = false
      order.expiresAt = null

      await order.save()

      console.log(`⛔ Order ${order.orderNumber} expired & reservation released`)
    }
  } catch (err) {
    console.error("❌ Error in expireOrders job:", err)
  }
})
