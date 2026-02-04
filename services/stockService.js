const Product = require('../models/Product');

async function restoreStockForOrder(orderId, webhookData) {
  try {
    console.log('🔄 Restoring stock for:', orderId);
    
    // Get variants from webhook (already parsed)
    let variants = webhookData.variants || webhookData;
    if (typeof variants === 'string') variants = JSON.parse(variants);
    
    for (let variant of variants) {
      const { color, size, type, quantity = 1 } = variant;
      
      // Find product with matching variant
      const products = await Product.findAll({
        where: { /* your product search logic */ }
      });
      
      // Update matching variant quantity
      for (let product of products) {
        const targetVariant = product.variants?.find(v => 
          v.color === color && v.size === size && v.type === type
        );
        if (targetVariant) {
          targetVariant.quantity = (targetVariant.quantity || 0) + quantity;
          await product.save();
          console.log(`✅ +${quantity} ${color}-${size}-${type}`);
        }
      }
    }
    
    return { success: true, restored: variants.length };
  } catch (err) {
    console.error('❌ Stock restore failed:', err);
    return { success: false };
  }
}

module.exports = { restoreStockForOrder };
