require('dotenv').config();
const sequelize = require('./config/db');
const Order = require('./models/Order');
const OrderItem = require('./models/OrderItem');
const setupAssociations = require('./models/associations');
const { cleanupExpiredReservations } = require('./controllers/orderController');

(async () => {
  try {
    await sequelize.authenticate();
    console.log('✅ DB connected');

    // MUST call this BEFORE any queries
    setupAssociations();

    // Optional: log associations for debugging
    console.log('Order associations:', Order.associations);
    console.log('OrderItem associations:', OrderItem.associations);

    await cleanupExpiredReservations();
    console.log('✅ Cleanup finished');
    process.exit(0);
  } catch (error) {
    console.error('❌ Cleanup test failed:', error);
    process.exit(1);
  }
})();
