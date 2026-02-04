const cron = require("node-cron");
const { Op } = require("sequelize");
const Order = require("../models/Order");
const Product = require("../models/Product");
const OrderItem = require("../models/OrderItem");
const sequelize = require("../config/db");

cron.schedule("* * * * *", async () => {
  const transaction = await sequelize.transaction();

  try {
    const expiredOrders = await Order.findAll({
      where: {
        expiresAt: { [Op.lt]: new Date() },
        stockReserved: true,
        paymentStatus: { [Op.ne]: "paid" }
      },
      include: [{ model: OrderItem, as: "items" }],
      transaction
    });

    for (const order of expiredOrders) {
      for (const item of order.items) {
        const product = await Product.findByPk(item.productId, { transaction });
        if (!product) continue;

        let variants = JSON.parse(product.variants || "[]");
        const variantData = JSON.parse(item.variant || "{}");

        const index = variants.findIndex(v =>
          v.color === variantData.color &&
          v.size === variantData.size
        );

        if (index !== -1) {
          variants[index].quantity += Number(item.quantity);
        }

        await product.update(
          { variants, lastStockUpdate: new Date() },
          { transaction }
        );
      }

      await order.update({
        status: "cancelled",
        paymentStatus: "failed",
        stockReserved: false,
        expiresAt: null
      }, { transaction });

      console.log(`⛔ Order ${order.id} expired → stock restored`);
    }

    await transaction.commit();
  } catch (error) {
    await transaction.rollback();
    console.error("❌ Stock cleanup failed:", error);
  }
});
