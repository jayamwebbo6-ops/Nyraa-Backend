require("dotenv").config();
const Product = require("./models/Product");
const Category = require("./models/Category");
const sequelize = require("./config/db");

async function checkProducts() {
    try {
        await sequelize.authenticate();
        console.log("✅ DB Connected");

        const products = await Product.findAll({
            attributes: ['id', 'name', 'stock', 'reservedStock']
        });

        console.log(`📊 Found ${products.length} products in DB:`);
        products.forEach(p => {
            console.log(`[ID: ${p.id}] ${p.name} | Stock: ${p.stock} | Reserved: ${JSON.stringify(p.reservedStock)}`);
        });

        process.exit(0);
    } catch (error) {
        console.error("❌ Error:", error);
        process.exit(1);
    }
}

checkProducts();
