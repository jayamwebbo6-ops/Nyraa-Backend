const express = require("express");
const router = express.Router();
const authMiddleware = require("../middleware/authMiddleware");
// const { Cart, Product } = require("../models"); 

const Cart = require("../models/Cart");
const Product = require("../models/Product");
const { log } = require("winston");

// ========================
// Get cart items for a user
// ========================
router.get("/cart", authMiddleware, async (req, res) => {

    try {
        console.log(req.userId);

        const cartItems = await Cart.findAll({
            where: { userId: req.userId },
            include: [
                {
                    model: Product,
                    as: "product",
                    attributes: ["id", "name", "variants", "images", "slug"],
                    required: true,
                },
            ],
        });

        res.json({
            success: true,
            items: cartItems,
        });
    } catch (err) {
        console.log(err);
        res.status(500).json({ success: false, message: "Error fetching cart" });
    }
});

// ========================
// Add item to cart
// ========================
// router.post("/cart", authMiddleware, async (req, res) => {

//     console.log(req);

//     const { productId, size, color, quantity, price } = req.body;

//     if (!productId || !size || !color || !quantity || !price) {
//         return res.status(400).json({
//             success: false,
//             message: "All fields are required",
//         });
//     }

//     try {
//         // Check if item already exists in cart
//         const [cartItem, created] = await Cart.findOrCreate({
//             where: { userId: req.userId, productId, size, color },
//             defaults: { quantity, price }
//         });

//         if (!created) {
//             // If item exists, increment quantity
//             cartItem.quantity += quantity;
//             await cartItem.save();
//         }

//         res.status(201).json({
//             success: true,
//             message: created ? "Item added to cart" : "Item quantity updated",
//             item: cartItem,
//         });
//     } catch (error) {
//         console.error("Error adding to cart:", error);
//         res.status(500).json({
//             success: false,
//             message: "Failed to add to cart",
//             error: error.message,
//         });
//     }
// });

router.post("/cart", authMiddleware, async (req, res) => {
    const { productId, size, color, quantity, price, image } = req.body;

    if (!productId || !size || !color || !quantity || !price) {
        return res.status(400).json({
            success: false,
            message: "All fields are required",
        });
    }

    try {
        const product = await Product.findByPk(productId);
        if (!product) {
            return res.status(404).json({ success: false, message: "Product not found" });
        }

        let variants = [];
        try {
            variants = typeof product.variants === "string" ? JSON.parse(product.variants) : product.product.variants || product.variants || [];
        } catch (error) {
            variants = product.variants || [];
        }

        const variant = variants.find(v => v.color === color && v.size === size);
        if (!variant) {
            return res.status(400).json({ success: false, message: "Variant not found" });
        }

        const availableStock = Number(variant.quantity);

        const [cartItem, created] = await Cart.findOrCreate({
            where: { userId: req.userId, productId, size, color },
            defaults: {
                quantity: Math.min(quantity, availableStock),
                price,
                image,
            },
        });

        if (!created) {
            const newQuantity = cartItem.quantity + quantity;
            if (newQuantity > availableStock) {
                return res.status(400).json({
                    success: false,
                    message: `Only ${availableStock} units available in stock. You already have ${cartItem.quantity} in cart.`
                });
            }
            cartItem.quantity = newQuantity;
            cartItem.price = price;
            if (image) cartItem.image = image;
            await cartItem.save();
        }

        // Fetch with association to ensure frontend has all data
        const fullItem = await Cart.findOne({
            where: { id: cartItem.id },
            include: [
                {
                    model: Product,
                    as: "product",
                    attributes: ["id", "name", "variants", "images", "slug"],
                },
            ],
        });

        res.status(201).json({
            success: true,
            message: created ? "Item added to cart" : "Item quantity updated",
            item: fullItem,
        });
    } catch (error) {
        console.error("Error adding to cart:", error);
        res.status(500).json({
            success: false,
            message: "Failed to add to cart",
            error: error.message,
        });
    }
});


// ========================
// Clear item from cart
// ========================
router.delete("/cart/clear", authMiddleware, async (req, res) => {
    console.log("Clear cart route hit. User ID:", req.userId);

    try {
        const userId = req.userId;
        const deletedCount = await Cart.destroy({
            where: { userId }
        });

        if (deletedCount === 0) {
            return res.status(404).json({
                success: false,
                message: "No items found in cart"
            });
        }

        res.json({
            success: true,
            message: "All cart items cleared"
        });
    } catch (error) {
        console.error("Error clearing cart:", error);
        res.status(500).json({
            success: false,
            message: "Failed to clear cart",
            error: error.message
        });
    }
});

// ========================
// Update cart item quantity
// ========================
router.put("/cart/:id", authMiddleware, async (req, res) => {
    const { quantity } = req.body;
    const cartId = req.params.id;

    if (!quantity) {
        return res.status(400).json({
            success: false,
            message: "Quantity is required",
        });
    }

    try {
        const cartItem = await Cart.findOne({
            where: { id: cartId, userId: req.userId },
            include: [{ model: Product, as: 'product' }]
        });

        if (!cartItem) {
            return res.status(404).json({ success: false, message: "Cart item not found" });
        }

        // Validate stock
        let variants = [];
        try {
            variants = typeof cartItem.product.variants === "string"
                ? JSON.parse(cartItem.product.variants)
                : cartItem.product.variants || [];
        } catch (error) {
            variants = cartItem.product.variants || [];
        }

        const variant = variants.find(v => v.color === cartItem.color && v.size === cartItem.size);
        if (variant) {
            const availableStock = Number(variant.quantity);
            if (quantity > availableStock) {
                return res.status(400).json({
                    success: false,
                    message: `Only ${availableStock} units available in stock.`
                });
            }
        }

        cartItem.quantity = quantity;
        await cartItem.save();

        res.json({ success: true, message: "Cart updated", item: cartItem });
    } catch (error) {
        console.error("Error updating cart:", error);
        res.status(500).json({
            success: false,
            message: "Failed to update cart",
            error: error.message,
        });
    }
});

// ========================
// Remove item from cart
// ========================
router.delete("/cart/:id", authMiddleware, async (req, res) => {
    const cartId = req.params.id;

    try {
        const cartItem = await Cart.findOne({ where: { id: cartId, userId: req.userId } });

        if (!cartItem) {
            return res.status(404).json({ success: false, message: "Cart item not found" });
        }

        await cartItem.destroy();

        res.json({ success: true, message: "Cart item removed" });
    } catch (error) {
        console.error("Error removing cart item:", error);
        res.status(500).json({
            success: false,
            message: "Failed to remove cart item",
            error: error.message,
        });
    }
});





module.exports = router;
