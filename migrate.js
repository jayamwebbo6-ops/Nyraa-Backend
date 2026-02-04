require('dotenv').config();
const sequelize = require('./config/db');
const Product = require('./models/Product');
const Order = require('./models/Order');
const Category = require('./models/Category');

async function runMigration() {
    try {
        await sequelize.authenticate();
        console.log('✅ Connected to DB');

        console.log('🔄 Syncing Product...');
        await Product.sync({ alter: true });

        console.log('🔄 Syncing Order...');
        await Order.sync({ alter: true });

        console.log('✅ Migration completed successfully');
        process.exit(0);
    } catch (error) {
        console.error('❌ Migration failed:', error);
        process.exit(1);
    }
}

runMigration();
