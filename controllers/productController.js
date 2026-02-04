const Product = require("../models/Product")
const Category = require("../models/Category")
const { Op } = require("sequelize")
const path = require("path")
const fs = require("fs")
const { log } = require("console")

// -------------------------
// Helper functions
// -------------------------
const generateSlug = (name) =>
  name
    .toLowerCase()
    .replace(/[^a-z0-9 -]/g, "")
    .replace(/\s+/g, "-")
    .replace(/-+/g, "-")
    .trim();

const constructImageUrl = (imagePath, req) =>
  imagePath.startsWith("http") ? imagePath : `${req.protocol}://${req.get("host")}/${imagePath}`;

const parseJsonSafely = (data, fallback = []) => {
  if (!data) return fallback;
  if (Array.isArray(data)) return data;
  if (typeof data === "object") return data;

  try {
    const parsed = JSON.parse(data);
    // ✅ FORCE ARRAY - CRITICAL FIX
    return Array.isArray(parsed) ? parsed : fallback;
  } catch {
    return fallback;
  }
};



const getAllProducts = async (req, res) => {
  try {
    const {
      page = 1,
      limit = 12,
      search,
      category,
      brand,
      minPrice,
      maxPrice,
      availability,
      status,
      featured,
      sortBy = "createdAt",
      sortOrder = "DESC",
      size,
      material,
      cat_slug,
      style,
      color,
    } = req.query

    const offset = (parseInt(page) - 1) * parseInt(limit)
    const where = {}

    // -------------------------
    // Status filter
    // -------------------------
    if (status) {
      where.status = status
    } else {
      where.status = { [Op.ne]: "deleted" }
    }

    // -------------------------
    // Search filter
    // -------------------------
    if (search) {
      where[Op.or] = [
        { name: { [Op.like]: `%${search}%` } },
        { description: { [Op.like]: `%${search}%` } },
        { brand: { [Op.like]: `%${search}%` } },
      ]
    }

    // -------------------------
    // Category filter
    // -------------------------
    const categoryValue = category || cat_slug
    if (categoryValue) {
      const isNumeric = /^\d+$/.test(categoryValue)
      where[isNumeric ? "categoryId" : "cat_slug"] = categoryValue
    }

    // -------------------------
    // Brand filter
    // -------------------------
    if (brand) {
      where.brand = brand;
    }

    // -------------------------
    // Fetch products (AWAIT IS SAFE HERE ✅)
    // -------------------------
    const { count, rows } = await Product.findAndCountAll({
      where,
      order: [[sortBy, sortOrder.toUpperCase()]],
      limit: parseInt(limit),
      offset,
      include: [
        {
          model: Category,
          as: "category",
          attributes: ["id", "category", "cat_slug"],
          required: false,
        },
      ],
    })

    // -------------------------
    // Transform products
    // -------------------------
    const products = rows.map((product) => {
      const productData = product.toJSON()

      // Images
      const images = parseJsonSafely(productData.images, [])
      productData.images = images.map((img) =>
        constructImageUrl(img, req)
      )
      productData.image = productData.images[0] || null

      // Variants
      const variants = parseJsonSafely(productData.variants, [])

      // ✅ QTY CALCULATION (CORRECT PLACE)
      productData.qty = variants.reduce(
        (sum, v) => sum + Number(v.quantity || 0),
        0
      )

      productData.variants = variants.map((variant) => ({
        color: variant.color || "N/A",
        size: variant.size || "N/A",
        type: variant.type || "N/A",
        price: Number(variant.price) || 0,
        originalPrice: variant.originalPrice
          ? Number(variant.originalPrice)
          : null,
        quantity: Number(variant.quantity) || 0,
        images: parseJsonSafely(variant.images, []).map((img) =>
          constructImageUrl(img, req)
        ),
      }))

      // Category
      if (productData.category) {
        productData.categoryName = productData.category.category
        productData.cat_slug = productData.category.cat_slug
      }

      return productData
    })

    // -------------------------
    // Response
    // -------------------------
    res.json({
      success: true,
      data: {
        products,
        pagination: {
          currentPage: parseInt(page),
          totalPages: Math.ceil(count / limit),
          totalItems: count,
          itemsPerPage: parseInt(limit),
        },
      },
    })
  } catch (error) {
    console.error("Error fetching products:", error)
    res.status(500).json({
      success: false,
      message: "Failed to fetch products",
    })
  }
}


const getProductById = async (req, res) => {
  try {
    const { id } = req.params
    const isNumeric = /^\d+$/.test(id)

    const product = await Product.findOne({
      where: isNumeric ? { id } : { slug: id },
      include: [
        {
          model: Category,
          as: "category",
          attributes: ["id", "category", "cat_slug"],
          required: false,
        },
      ],
    })

    if (!product) {
      return res.status(404).json({
        success: false,
        message: "Product not found",
      })
    }

    const productData = product.toJSON()

    // -------------------------
    // Product images
    // -------------------------
    const images = parseJsonSafely(productData.images, [])
    productData.images = images.map((img) => constructImageUrl(img, req))
    productData.image = productData.images[0] || null

    if (productData.secondaryImage) {
      productData.secondaryImage = constructImageUrl(
        productData.secondaryImage,
        req
      )
    }

    // -------------------------
    // ✅ Parse and transform variants (FIXED)
    // -------------------------
    // -------------------------
    // ✅ Parse and transform variants (FIXED)
    // -------------------------
    const variants = parseJsonSafely(productData.variants, [])

    // ✅ ADD THIS: total quantity calculation
    const qty = variants.reduce(
      (sum, v) => sum + Number(v.quantity || 0),
      0
    )

    // ✅ ADD THIS LINE
    productData.qty = qty

    productData.variants = variants.map((variant) => {
      const rawImages = parseJsonSafely(variant.images, [])

      const normalizedImages = rawImages.map((img) =>
        constructImageUrl(img, req)
      )

      return {
        color: variant.color || "N/A",
        size: variant.size || "N/A",
        type: variant.type || "N/A",
        price: Number.parseFloat(variant.price) || 0,
        originalPrice: variant.originalPrice
          ? Number.parseFloat(variant.originalPrice)
          : null,
        quantity: Number.parseInt(variant.quantity) || 0,
        images: normalizedImages,
      }
    })


    // -------------------------
    // Specifications
    // -------------------------
    const specifications = parseJsonSafely(productData.specifications, [])
    productData.specifications = specifications.map((spec) => ({
      fabric: spec.Fabric || spec.fabric || "N/A",
      ...spec,
    }))

    // -------------------------
    // Category fields
    // -------------------------
    if (productData.category) {
      productData.cat_slug =
        productData.category.cat_slug || productData.cat_slug
      productData.categoryName = productData.category.category
    }

    await product.increment("viewCount")

    res.json({
      success: true,
      data: productData,
    })
  } catch (error) {
    console.error("Error fetching product:", error)
    res.status(500).json({
      success: false,
      message: "Failed to fetch product",
      error: error.message,
    })
  }
}

const createProduct = async (req, res) => {
  try {
    const productData = { ...req.body };

    console.log("Incoming product data:", productData);

    // -------------------------
    // Validate required fields
    // -------------------------
    if (
      !productData.name ||
      !productData.categoryId ||
      !productData.variants ||
      !productData.specifications
    ) {
      return res.status(400).json({
        success: false,
        message: "Name, categoryId, variants, and specifications are required",
      });
    }

    // -------------------------
    // Validate category
    // -------------------------
    const category = await Category.findByPk(productData.categoryId);
    if (!category) {
      return res.status(400).json({
        success: false,
        message: `Invalid categoryId: ${productData.categoryId}`,
      });
    }
    productData.cat_slug = category.cat_slug;

    // -------------------------
    // Generate unique slug
    // -------------------------
    productData.slug = productData.slug || generateSlug(productData.name);
    const existingSlug = await Product.findOne({ where: { slug: productData.slug } });
    if (existingSlug) {
      productData.slug = `${productData.slug}-${Date.now()}`;
    }

    // -------------------------
    // Product images
    // -------------------------
    let uploadedImages = []
    let firstVariantImage = null

    if (req.files?.productImages) {
      uploadedImages = req.files.productImages.map(
        (file) => `uploads/products/${file.filename}`
      )
      productData.images = uploadedImages
      productData.image = uploadedImages[0] || null
      productData.secondaryImage = uploadedImages[1] || null
    }

    // -------------------------
    // Parse variants
    // -------------------------
    let variants = typeof productData.variants === "string"
      ? JSON.parse(productData.variants)
      : productData.variants

    variants = variants.map((variant, index) => {
      const variantField = `variantImages_${index}`

      // multer already saved files to uploads/variants
      let variantImages = req.files?.[variantField]?.map(
        (file) => `uploads/variants/${file.filename}`
      ) || []

      // fallback for JSON filenames
      if (!variantImages.length && Array.isArray(variant.images)) {
        variantImages = variant.images.map((img) =>
          img.startsWith("uploads/") ? img : `uploads/variants/${img}`
        )
      }

      return { ...variant, images: variantImages }
    })


    console.log("variants :", variants);


    // -------------------------
    // Final variant mapping
    // -------------------------
    productData.variants = variants.map((variant) => ({
      color: variant.color || "",
      size: variant.size || "",
      type: variant.type || "",
      price: Number.parseFloat(variant.price) || 0,
      originalPrice: variant.originalPrice ? Number.parseFloat(variant.originalPrice) : null,
      quantity: Number.parseInt(variant.quantity) || 0,
      images: variant.images,
    }));

    // -------------------------
    // Parse specifications
    // -------------------------
    // if (typeof productData.specifications === "string") {
    //   productData.specifications = JSON.parse(productData.specifications);
    // }

    // productData.specifications = productData.specifications.map((spec) => ({
    //   Fabric: spec.value || spec.Fabric || "",
    // }));

    // ---- Parse specifications (multipart/form-data fix) 
    if (typeof productData.specifications === "string") {
      try { productData.specifications = JSON.parse(productData.specifications) }
      catch (err) {
        return res.status(400).json({ success: false, message: "Invalid specifications JSON", })
      }
    }
    productData.specifications = productData.specifications.map((spec) => ({ [spec.name]: spec.value, }))

    // -------------------------
    // SEO fields
    // -------------------------
    productData.seoTitle = productData.metaTitle || productData.seoTitle;
    productData.metaKeywords = productData.keywords || productData.metaKeywords;
    delete productData.metaTitle;
    delete productData.keywords;

    productData.featured =
      productData.featured === "true" || productData.featured === true;

    // -------------------------
    // Save product
    // -------------------------
    const product = await Product.create(productData);

    res.status(201).json({
      success: true,
      message: "Product created successfully",
      data: product,
    });
  } catch (error) {
    console.error("Error creating product:", error);

    // Delete uploaded files on failure
    if (req.files) {
      Object.values(req.files).flat().forEach((file) => {
        const filePath = path.join(__dirname, "..", file.path);
        fs.unlink(filePath, () => { });
      });
    }

    res.status(500).json({
      success: false,
      message: `Failed to create product: ${error.message}`,
    });
  }
};

// Update product with image upload
const updateProduct = async (req, res) => {
  try {
    const { id } = req.params;
    const updateData = { ...req.body };

    console.log(updateData);



    let product = await Product.findByPk(id);
    if (!product) return res.status(404).json({ success: false, message: "Product not found" });

    // ------------------------------------------
    // PRODUCT MAIN IMAGES
    // ------------------------------------------
    if (req.files && req.files.images) {
      const uploaded = req.files.images.map(f => `uploads/products/${f.filename}`);

      updateData.images = uploaded;
      updateData.image = uploaded[0] || null;
      updateData.secondaryImage = uploaded[1] || null;
    } else if (updateData.existingImages) {
      updateData.images = JSON.parse(updateData.existingImages);
      updateData.image = updateData.images[0] || null;
      updateData.secondaryImage = updateData.images[1] || null;
    }

    // ------------------------------------------
    // VARIANTS + VARIANT IMAGES
    // ------------------------------------------

    // if (updateData.variants) {
    //   const BASE_URL = `${req.protocol}://${req.get("host")}`;

    //   let variants = JSON.parse(updateData.variants);

    //   variants = variants.map((variant, vIndex) => {

    //     let images = [];

    //     // -------------------------
    //     // Keep existing images AS-IS
    //     // -------------------------
    //     if (Array.isArray(variant.images)) {
    //       images = variant.images.map((img) => {
    //         if (img.startsWith("http")) return img;
    //         return `${BASE_URL}/uploads/variants/${img}`;
    //       });
    //     }

    //     // -------------------------
    //     // Append new uploaded images
    //     // -------------------------
    //     const uploadedFiles = Object.keys(req.files || {})
    //       .filter((key) => key.startsWith(`variantImages_${vIndex}`))
    //       .flatMap((key) => req.files[key]);

    //     uploadedFiles.forEach((file) => {
    //       images.push(`${BASE_URL}/uploads/variants/${file.filename}`);
    //     });

    //     return {
    //       ...variant,
    //       images, // ✅ duplicates allowed
    //     };
    //   });

    //   updateData.variants = variants;
    // }

    if (updateData.variants) {
      let variants = JSON.parse(updateData.variants);

      variants = variants.map((variant, vIndex) => {
        let images = [];

        // -------------------------
        // Keep existing images (relative only)
        // -------------------------
        if (Array.isArray(variant.images)) {
          images = variant.images.map((img) => {
            if (!img) return null;

            // Always extract filename only
            const filename = img.split("/").pop();
            return `uploads/variants/${filename}`;
          }).filter(Boolean);
        }

        // -------------------------
        // Append new uploaded images
        // -------------------------
        const uploadedFiles = Object.keys(req.files || {})
          .filter((key) => key.startsWith(`variantImages_${vIndex}`))
          .flatMap((key) => req.files[key]);

        uploadedFiles.forEach((file) => {
          images.push(`uploads/variants/${file.filename}`);
        });

        return {
          ...variant,
          images, // ✅ duplicates allowed
        };
      });

      updateData.variants = variants;
    }




    console.log("UpdateData :", updateData.variants);


    if (updateData.specifications) {
      if (typeof updateData.specifications === "string") {
        try { updateData.specifications = JSON.parse(updateData.specifications) }
        catch { return res.status(400).json({ success: false, message: "Invalid specifications JSON", }) }
      }
      updateData.specifications = updateData.specifications.map((spec) => ({ [spec.name]: spec.value, }))
    }

    // ------------------------------------------
    // Update product in DB
    // ------------------------------------------
    await product.update(updateData);

    res.json({
      success: true,
      message: "Product updated successfully",
      data: product,
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// Delete product
const deleteProduct = async (req, res) => {
  try {
    const { id } = req.params

    const product = await Product.findByPk(id)
    if (!product) {
      return res.status(404).json({
        success: false,
        message: "Product not found",
      })
    }

    // Delete associated images
    const images = parseJsonSafely(product.images, [])
    images.forEach((imagePath) => {
      const fullPath = path.join(__dirname, "..", imagePath)
      if (fs.existsSync(fullPath)) {
        fs.unlink(fullPath, (err) => {
          if (err) console.error("Error deleting image:", err)
        })
      }
    })

    await product.destroy()

    res.json({
      success: true,
      message: "Product deleted successfully",
    })
  } catch (error) {
    console.error("Error deleting product:", error)
    res.status(500).json({
      success: false,
      message: "Failed to delete product",
      error: error.message,
    })
  }
}

// Search products
const searchProducts = async (req, res) => {
  try {
    const { q, limit = 10 } = req.query

    if (!q) {
      return res.status(400).json({
        success: false,
        message: "Search query is required",
      })
    }

    const products = await Product.findAll({
      where: {
        [Op.or]: [
          { name: { [Op.like]: `%${q}%` } },
          { description: { [Op.like]: `%${q}%` } },
          { brand: { [Op.like]: `%${q}%` } },
          { cat_slug: { [Op.like]: `%${q}%` } },
        ],
        status: "active",
      },
      limit: Number.parseInt(limit),
      attributes: ["id", "name", "slug", "brand", "cat_slug", "images", "variants", "specifications"],
      order: [["salesCount", "DESC"]],
      include: [
        {
          model: Category,
          as: "category",
          attributes: ["id", "category", "cat_slug"],
          required: false,
        },
      ],
    })

    const transformedProducts = products.map((product) => {
      const productData = product.toJSON()

      // Parse and transform images
      const images = parseJsonSafely(productData.images, [])
      productData.images = images.map((img) => constructImageUrl(img, req))

      // Parse variants and specifications
      productData.variants = parseJsonSafely(productData.variants, [])
      productData.specifications = parseJsonSafely(productData.specifications, [])

      return productData
    })

    res.json({
      success: true,
      data: transformedProducts,
    })
  } catch (error) {
    console.error("Error searching products:", error)
    res.status(500).json({
      success: false,
      message: "Failed to search products",
      error: error.message,
    })
  }
}

// Get product statistics
const getProductStats = async (req, res) => {
  try {
    const totalProducts = await Product.count()
    const activeProducts = await Product.count({ where: { status: "active" } })
    const outOfStockProducts = await Product.count({ where: { availability: "out_of_stock" } })
    const featuredProducts = await Product.count({ where: { featured: true } })

    const lowStockProducts = await Product.count({
      where: {
        stock: { [Op.lte]: Product.sequelize.col("lowStockThreshold") },
      },
    })

    const topSellingProducts = await Product.findAll({
      order: [["salesCount", "DESC"]],
      limit: 10,
      attributes: ["id", "name", "salesCount", "images"],
    })

    const productsByCategory = await Product.findAll({
      attributes: ["cat_slug", [Product.sequelize.fn("COUNT", Product.sequelize.col("id")), "count"]],
      group: ["cat_slug"],
      order: [[Product.sequelize.literal("count"), "DESC"]],
    })

    res.json({
      success: true,
      data: {
        overview: {
          totalProducts,
          activeProducts,
          outOfStockProducts,
          featuredProducts,
          lowStockProducts,
        },
        topSellingProducts,
        productsByCategory,
      },
    })
  } catch (error) {
    console.error("Error fetching product stats:", error)
    res.status(500).json({
      success: false,
      message: "Failed to fetch product statistics",
      error: error.message,
    })
  }
}

module.exports = {
  getAllProducts,
  getProductById,
  createProduct,
  updateProduct,
  deleteProduct,
  searchProducts,
  getProductStats,
}
