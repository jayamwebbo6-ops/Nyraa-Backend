const cron = require('node-cron');
const Order = require('../models/Order');
const Product = require('../models/Product');

cron.schedule('*/1 * * * *', async () => {  // Every minute
  const tenMinAgo = new Date(Date.now() - 10*60*1000);
  const abandonedOrders = await Order.find({
    status: { $nin: ['paid', 'cancelled'] },
    createdAt: { $lt: tenMinAgo }
  });

  for (const order of abandonedOrders) {
    for (const item of order.items) {
      await Product.findByIdAndUpdate(item.id, {
        $inc: { [`reservedStock.${order._id}`]: -item.quantity }
      });
    }
    await Order.updateOne({ _id: order._id }, { status: 'abandoned' });
    io.emit('stockUpdate', order.items.map(i=>i.id));
  }
});
