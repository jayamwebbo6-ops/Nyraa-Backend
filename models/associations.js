const User = require("./User");
const Product = require("./Product");
const Order = require("./Order");
const OrderItem = require("./OrderItem");
const OrderStatusHistory = require("./OrderStatusHistory");
const Address = require("./Address");
const Wishlist = require('./Wishlist');
const Cart = require('./Cart'); // ✅ Added Cart

const setupAssociations = () => {
  // ---------------- User - Order ----------------
  User.hasMany(Order, {
    foreignKey: "userId",
    as: "orders",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  Order.belongsTo(User, {
    foreignKey: "userId",
    as: "user",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  // ---------------- User - Address ----------------
  User.hasMany(Address, {
    foreignKey: "userId",
    as: "userAddresses",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  Address.belongsTo(User, {
    foreignKey: "userId",
    as: "user",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  // ---------------- Order - OrderItem ----------------
  Order.hasMany(OrderItem, {
    foreignKey: "orderId",
    as: "items",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  OrderItem.belongsTo(Order, {
    foreignKey: "orderId",
    as: "order",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  // ---------------- Product - OrderItem ----------------
  Product.hasMany(OrderItem, {
    foreignKey: "productId",
    as: "orderItems",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  OrderItem.belongsTo(Product, {
    foreignKey: "productId",
    as: "product",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  // ---------------- Order - StatusHistory ----------------
  Order.hasMany(OrderStatusHistory, {
    foreignKey: "orderId",
    as: "statusHistory",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  OrderStatusHistory.belongsTo(Order, {
    foreignKey: "orderId",
    as: "order",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  // ---------------- User - Wishlist ----------------
  User.hasMany(Wishlist, {
    foreignKey: "userId",
    as: "wishlists",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  Wishlist.belongsTo(User, {
    foreignKey: "userId",
    as: "user",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  // ---------------- Product - Wishlist ----------------
  Product.hasMany(Wishlist, {
    foreignKey: "productId",
    as: "wishlists",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  Wishlist.belongsTo(Product, {
    foreignKey: "productId",
    as: "product",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  // ---------------- User + Product - Cart ----------------
  User.hasMany(Cart, {
    foreignKey: "userId",
    as: "cartItems",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  Cart.belongsTo(User, {
    foreignKey: "userId",
    as: "user",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  Product.hasMany(Cart, {
    foreignKey: "productId",
    as: "cartItems",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  Cart.belongsTo(Product, {
    foreignKey: "productId",
    as: "product",
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
  });

  console.log("✅ Model associations set up successfully");
};

module.exports = setupAssociations;
