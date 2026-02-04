const express = require("express");
const router = express.Router();
const authMiddleware = require("../middleware/authMiddleware");
const Wishlist = require("../models/Wishlist");
const Product = require("../models/Product");

// ---------------------------
// GET user's wishlist
// ---------------------------
router.get("/wishlist", authMiddleware, async (req, res) => {
  try {
    const wishlistItems = await Wishlist.findAll({
      where: { userId: req.userId },
      include: [
        {
          model: Product,
          as: "product",
          attributes: ["id", "name", "variants", "images", "slug"],
          required: true,
        },
      ],
      order: [["createdAt", "DESC"]],
    });

    const formattedItems = wishlistItems.map((item) => {
      let variants = [];
      let productImages = [];
      let wishlistImage = "https://via.placeholder.com/100";

      try {
        variants =
          typeof item.product.variants === "string"
            ? JSON.parse(item.product.variants)
            : item.product.variants || [];

        productImages =
          typeof item.product.images === "string"
            ? JSON.parse(item.product.images)
            : item.product.images || [];
      } catch (err) {
        console.error("Parse error:", err);
      }

      // Pick first variant image if available
      if (variants.length && Array.isArray(variants[0].images) && variants[0].images.length) {
        const img = variants[0].images[0];
        wishlistImage = img.startsWith("http") ? img : `http://localhost:5000/${img}`;
      }
      // fallback to product image
      else if (productImages.length) {
        const img = productImages[0];
        wishlistImage = img.startsWith("http") ? img : `http://localhost:5000/${img}`;
      }

      return {
        productId: item.product.id,
        name: item.product.name,
        slug: item.product.slug,
        price: variants.length ? variants[0].price : 0,
        image: wishlistImage,
        color: variants.length ? variants[0].color : "",
        variantIndex: 0,
        addedAt: item.createdAt,
      };
    });

    res.json({
      success: true,
      items: formattedItems,
      count: formattedItems.length,
    });
  } catch (error) {
    console.error("Error fetching wishlist:", error);
    res.status(500).json({
      success: false,
      message: "Failed to fetch wishlist",
      error: error.message,
    });
  }
});

// ---------------------------
// ADD item to wishlist
// ---------------------------
router.post("/wishlist", authMiddleware, async (req, res) => {
  const { productId, variantIndex = 0 } = req.body;

  if (!productId) {
    return res.status(400).json({
      success: false,
      message: "Product ID is required",
    });
  }

  try {
    const product = await Product.findByPk(productId, {
      attributes: ["id", "name", "variants", "images", "slug"],
    });

    if (!product) {
      return res.status(404).json({
        success: false,
        message: "Product not found",
      });
    }

    const alreadyExists = await Wishlist.findOne({
      where: { userId: req.userId, productId },
    });

    if (alreadyExists) {
      return res.status(400).json({
        success: false,
        message: "Product already in wishlist",
      });
    }

    // Parse variants
    let variants = [];
    try {
      variants =
        typeof product.variants === "string"
          ? JSON.parse(product.variants)
          : product.variants || [];
    } catch (err) {
      console.error("Variant parse error:", err);
    }

    const selectedVariant = variants[variantIndex] || variants[0] || {};

    // Pick image
    let imagePath = null;
    if (Array.isArray(selectedVariant.images) && selectedVariant.images.length) {
      imagePath = selectedVariant.images[0].replace("http://localhost:5000", "");
    } else {
      let images = [];
      try {
        images =
          typeof product.images === "string"
            ? JSON.parse(product.images)
            : product.images || [];
      } catch { }
      imagePath = images.length ? images[0].replace("http://localhost:5000", "") : null;
    }

    const wishlistItem = await Wishlist.create({
      userId: req.userId,
      productId,
      image: imagePath,
    });

    res.status(201).json({
      success: true,
      message: "Product added to wishlist",
      item: {
        productId: product.id,
        name: product.name,
        slug: product.slug,
        price: selectedVariant.price || 0,
        color: selectedVariant.color || "",
        size: selectedVariant.size || "",
        image: imagePath
          ? `http://localhost:5000/${imagePath}`
          : "https://via.placeholder.com/100",
        addedAt: wishlistItem.createdAt,
      },
    });
  } catch (error) {
    console.error("Wishlist error:", error);
    res.status(500).json({
      success: false,
      message: "Failed to add to wishlist",
      error: error.message,
    });
  }
});

// ---------------------------
// REMOVE item from wishlist
// ---------------------------
router.delete("/wishlist/:productId", authMiddleware, async (req, res) => {
  const { productId } = req.params;

  try {
    const wishlistItem = await Wishlist.findOne({
      where: { userId: req.userId, productId },
    });

    if (!wishlistItem) {
      return res.status(404).json({
        success: false,
        message: "Product not found in wishlist",
      });
    }

    await wishlistItem.destroy();

    res.json({
      success: true,
      message: "Product removed from wishlist",
    });
  } catch (error) {
    console.error("Error removing from wishlist:", error);
    res.status(500).json({
      success: false,
      message: "Failed to remove from wishlist",
      error: error.message,
    });
  }
});

module.exports = router;
