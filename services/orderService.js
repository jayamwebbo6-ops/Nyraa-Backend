// // Order service for API calls
// const Order = require("../models/Order");
// async function createOrder(orderData) {
//   try {
//     const order = await Order.create(orderData);
//     return order;
//   } catch (err) {
//     console.error("Error creating order:", err.message);
//     throw err;
//   }
// }


// In POST /api/orders
const createOrder = async (req, res) => {
  const orderId = new mongoose.Types.ObjectId();  // Generate early
  const session = await mongoose.startSession();
  
  try {
    await session.withTransaction(async () => {
      for (const item of req.body.items) {
        const product = await Product.findById(item.id).session(session);
        const totalReserved = Object.values(product.reservedStock).reduce((a,b)=>a+b,0);
        if (product.stock - totalReserved < item.quantity) {
          throw new Error(`${product.name} insufficient stock`);
        }
        await Product.findByIdAndUpdate(item.id, {
          $set: { [`reservedStock.${orderId}`]: item.quantity }
        }, { session });
      }
      // Save order with status: 'pending', orderId
      const order = await Order.create([req.body], { session });
    });
    io.emit('stockUpdate', { products: req.body.items.map(i=>i.id) });  // Real-time
    res.json({ id: orderId });
  } catch (err) {
    res.status(400).json({ error: err.message });
  } finally {
    session.endSession();
  }
};


// module.exports = { createOrder };
// const API_BASE_URL = "http://localhost:5000/api"

// // Get auth token from localStorage
// const getAuthToken = () => {
//   return localStorage.getItem("token")
// }

// // Update the getAuthHeaders function to match your backend's expected format
// const getAuthHeaders = () => {
//   const token = getAuthToken()
//   return {
//     "Content-Type": "application/json",
//     Authorization: token ? `Bearer ${token}` : "",
//   }
// }

// export const orderService = {
//   // Create new order
//   createOrder: async (orderData) => {
//     try {
//       const response = await fetch(`${API_BASE_URL}/orders`, {
//         method: "POST",
//         headers: getAuthHeaders(),
//         body: JSON.stringify(orderData),
//       })

//       const result = await response.json()

//       if (!response.ok) {
//         throw new Error(result.message || "Failed to create order")
//       }

//       return result
//     } catch (error) {
//       console.error("Create order error:", error)
//       throw error
//     }
//   },

//   // Get user orders
//   getUserOrders: async (page = 1, limit = 10, status = null) => {
//     try {
//       const params = new URLSearchParams({
//         page: page.toString(),
//         limit: limit.toString(),
//       })

//       if (status) {
//         params.append("status", status)
//       }

//       const response = await fetch(`${API_BASE_URL}/orders?${params}`, {
//         method: "GET",
//         headers: getAuthHeaders(),
//       })

//       const result = await response.json()

//       if (!response.ok) {
//         throw new Error(result.message || "Failed to fetch orders")
//       }

//       return result
//     } catch (error) {
//       console.error("Get orders error:", error)
//       throw error
//     }
//   },

//   // Get single order
//   getOrder: async (orderId) => {
//     try {
//       const response = await fetch(`${API_BASE_URL}/orders/${orderId}`, {
//         method: "GET",
//         headers: getAuthHeaders(),
//       })

//       const result = await response.json()

//       if (!response.ok) {
//         throw new Error(result.message || "Failed to fetch order")
//       }

//       return result
//     } catch (error) {
//       console.error("Get order error:", error)
//       throw error
//     }
//   },

//   // Update order status (cancel order)
//   updateOrderStatus: async (orderId, status, notes = "") => {
//     try {
//       const response = await fetch(`${API_BASE_URL}/orders/${orderId}/status`, {
//         method: "PATCH",
//         headers: getAuthHeaders(),
//         body: JSON.stringify({ status, notes }),
//       })

//       const result = await response.json()

//       if (!response.ok) {
//         throw new Error(result.message || "Failed to update order status")
//       }

//       return result
//     } catch (error) {
//       console.error("Update order status error:", error)
//       throw error
//     }
//   },

//   // Get order statistics
//   getOrderStats: async () => {
//     try {
//       const response = await fetch(`${API_BASE_URL}/orders/stats`, {
//         method: "GET",
//         headers: getAuthHeaders(),
//       })

//       const result = await response.json()

//       if (!response.ok) {
//         throw new Error(result.message || "Failed to fetch order stats")
//       }

//       return result
//     } catch (error) {
//       console.error("Get order stats error:", error)
//       throw error
//     } 
//   },
// }


// const logger = require('../utils/logger');

// // Example function to create an order
// async function createOrder(orderData) {
//   try {
//     // Your order creation logic here
//     logger.info(`Creating order for customer: ${orderData.customerId}`);
    
//     // Simulate order creation
//     const order = { id: 123, ...orderData };

//     logger.info(`Order created successfully with ID: ${order.id}`);
//     return order;
//   } catch (error) {
//     logger.error(`Error creating order: ${error.message}`);
//     throw error; // Re-throw to handle in routes if needed
//   }
// }

// module.exports = { createOrder };

//  // Update payment status
// // ADD THIS as LAST function in orderService object:
// // ADD THIS as LAST function (before final closing brace):
