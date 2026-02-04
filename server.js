require("dotenv").config()
const express = require("express")
const cors = require("cors")
const sequelize = require("./config/db")
const authRoutes = require("./routes/authRoutes")
const productRoutes = require("./routes/productRoutes")
const categoryRoutes = require("./routes/categoryRoutes")
const colorRoutes = require("./routes/units/colorRoutes")
const sizeRoutes = require("./routes/units/sizeRoutes")
const orderRoutes = require("./routes/orderRoutes")
const healthRoutes = require("./routes/healthRoutes")
const addressRoutes = require("./routes/addressRoutes")
const wishlistRoutes = require("./routes/wishlistRoutes")
const customerRoutes = require("./routes/customerRoutes")
const cartRoutes = require("./routes/cartRoutes")

const Admin = require("./models/Admin")
const User = require("./models/User")
const Product = require("./models/Product")
const Category = require("./models/Category")
const Color = require("./models/units/Color")
const Size = require("./models/units/Size")
const Order = require("./models/Order")
const OrderItem = require("./models/OrderItem")
const OrderStatusHistory = require("./models/OrderStatusHistory")
const Wishlist = require("./models/Wishlist")
const bcrypt = require("bcryptjs")
const path = require("path")
const fs = require("fs")




const setupAssociations = require("./models/associations")

const app = express()

const uploadDirs = ["uploads", "uploads/products", "uploads/avatars", "uploads/variants", "uploads/returns"]

uploadDirs.forEach((dir) => {
  const fullPath = path.join(__dirname, dir)
  if (!fs.existsSync(fullPath)) {
    fs.mkdirSync(fullPath, { recursive: true })
  }
})

app.use(express.json({ limit: "50mb" }))
app.use(express.urlencoded({ extended: true, limit: "50mb" }))
app.use(
  cors({
    origin: ["http://localhost:5173", "http://localhost:5174", "http://localhost:3000"],
    credentials: true,
  }),
)

app.use(
  "/uploads",
  express.static(path.join(__dirname, "uploads"), {
    maxAge: "1d",
    etag: true,
    lastModified: true,
  })
)

app.get("/uploads/*", (req, res) => {
  console.log(`Image not found: ${req.path}`)
  res.status(404).json({
    success: false,
    message: "Image not found",
    path: req.path,
  })
})

app.get("/", (req, res) => {
  res.json({ success: true, message: "Server is running 🚀" })
})

app.use("/api/health", healthRoutes)

app.get("/api/test", (req, res) => {
  res.json({
    success: true,
    message: "Order API is working",
    timestamp: new Date().toISOString(),
  })
})

app.use("/api/auth", authRoutes)
app.use("/api", productRoutes)
app.use("/api/categories", categoryRoutes)
app.use("/api", colorRoutes)
app.use("/api", sizeRoutes)
app.use("/api/orders", orderRoutes)
app.use("/api/addresses", addressRoutes)
app.use("/api", cartRoutes)
app.use("/api", wishlistRoutes)
app.use("/api/customers", customerRoutes)

async function testConnection() {
  try {
    await sequelize.authenticate()
    console.log("✅ Database connection established successfully.")
  } catch (error) {
    console.error("❌ Unable to connect to the database:", error)
    process.exit(1)
  }
}

const PORT = process.env.PORT || 5000;

async function startServer() {
  await testConnection()

  try {
    setupAssociations()
    console.log('Order associations:', Order.associations);
    console.log('OrderItem associations:', OrderItem.associations);

    await sequelize.sync({ force: false, alter: false })

    // Explicitly sync Product and Order to update schema
    await Product.sync({ alter: true });
    await Order.sync({ alter: true });

    console.log("✅ Database synchronized successfully")

    const existingAdmin = await Admin.findOne({ where: { email: "admin@nyraa.com" } })
    if (!existingAdmin) {
      const salt = await bcrypt.genSalt(10)
      const hashedPassword = await bcrypt.hash("admin123", salt)

      await Admin.create({
        username: "admin",
        email: "admin@nyraa.com",
        password: hashedPassword,
        name: "Administrator",
        phone: "+91 98765 43210",
        avatar: "",
        joinDate: new Date().toISOString().split("T")[0],
        role: "Administrator",
      })

      console.log("✅ Default admin user created")
    }

    // ✅ FIXED CRON JOB - AFTER DATABASE SYNC
    const cron = require('node-cron');
    const { cleanupExpiredReservations } = require('./controllers/orderController');

    cron.schedule('*/5 * * * *', async () => {
      console.log('[2026-01-26 13:55:00] INFO: 🕒 Checking for expired orders...');
      try {
        console.log('🧹 Running stock cleanup...');
        await cleanupExpiredReservations();
        console.log('✅ Stock cleanup completed');
      } catch (error) {
        console.error('❌ Stock cleanup failed:', error.message);
      }
    });
    console.log('🕒 Order expiry job started ✅');

    // ✅ START SERVER LAST - AFTER ALL SETUP
    app.listen(PORT, () => {
      console.log(`🚀 Server running on port ${PORT}`)
      console.log(`🌐 Server URL: http://localhost:${PORT}`)
      console.log(`📊 Health check: http://localhost:${PORT}/api/health`)
      console.log(`🧪 Test endpoint: http://localhost:${PORT}/api/test`)
      console.log(`🔐 Default Admin Credentials:`)
      console.log(`   Username: admin`)
      console.log(`   Password: admin123`)
    })

  } catch (error) {
    console.error("❌ Server startup error:", error)
    process.exit(1)
  }
}


app.use("*", (req, res) => {
  console.log(`404 - Route not found: ${req.method} ${req.originalUrl}`)
  res.status(404).json({
    success: false,
    message: `Route not found: ${req.method} ${req.originalUrl}`,
  })
})

startServer()

module.exports = app