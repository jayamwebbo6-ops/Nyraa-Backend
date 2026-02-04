const nodemailer = require('nodemailer');
require('dotenv').config();

class EmailService {
  constructor() {
    this.transporter = nodemailer.createTransport({
      service: 'gmail',
      auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS
      }
    });
  }

  // ✅ AMAZON-STYLE ORDER CONFIRMATION
  async sendOrderConfirmation(orderData) {
    const isSuccess = orderData.paymentStatus === 'paid';
    const statusColor = isSuccess ? '#28a745' : '#dc3545';
    const statusIcon = isSuccess ? '✅' : '❌';
    const statusText = isSuccess ? 'Confirmed' : 'Payment Failed';

    const mailOptions = {
      from: `"Nyraa" <${process.env.EMAIL_USER}>`,
      to: orderData.customerEmail,
      cc: 'admin@yourstore.com',
      subject: `${statusIcon} Order ${statusText}! #${orderData.orderId}`,
      html: `
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; background: #f6f6f6; padding: 20px;">
          <div style="background: white; border-radius: 8px; overflow: hidden; box-shadow: 0 4px 12px rgba(0,0,0,0.1);">
            
            <!-- Header -->
            <div style="background: ${isSuccess ? 'linear-gradient(135deg, #1ebd5b, #12d896)' : '#f81810'}; color: white; padding: 30px; text-align: center;">
              <h1 style="margin: 0; font-size: 28px;">${statusText}!</h1>
              <p style="margin: 5px 0 0 0; opacity: 0.9;">Order #${orderData.orderId}</p>
            </div>

            <!-- Content -->
            <div style="padding: 30px;">
              <h2 style="color: #333; margin-top: 0;">Hello ${orderData.customerName},</h2>
              <p style="color: #666; line-height: 1.6;">
                ${isSuccess
          ? "Your order has been successfully placed and is being processed."
          : "We encountered an issue with your payment. Your order reservation is held for 10 minutes."}
              </p>

              <!-- Order Summary Card -->
              <div style="background: #f8f9fa; padding: 20px; border-radius: 8px; margin: 25px 0; border-left: 4px solid ${statusColor};">
                <h3 style="margin-top: 0; color: #333;">📋 Order Summary</h3>
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px; font-size: 14px;">
                  <div><strong>Total:</strong> ₹${orderData.total}</div>
                  <div><strong>Payment:</strong> ${orderData.paymentMethod}</div>
                  <div><strong>Order Date:</strong> ${new Date().toLocaleDateString()}</div>
                  <div><strong>Status:</strong> <span style="color: ${statusColor};">${statusIcon} ${statusText}</span></div>
                </div>
              </div>

              <!-- Shipping Address -->
              <div style="background: #e8f4fd; padding: 20px; border-radius: 8px; margin: 25px 0;">
                <h4 style="margin-top: 0; color: #1976d2;">📦 Shipping To</h4>
                <p style="margin: 5px 0; font-weight: 500;">${orderData.shippingAddress.name}</p>
                <p style="margin: 5px 0;">${orderData.shippingAddress.street}</p>
                <p style="margin: 5px 0;">${orderData.shippingAddress.city}, ${orderData.shippingAddress.state} ${orderData.shippingAddress.zip}</p>
                <p style="margin: 5px 0;"><strong>Phone:</strong> ${orderData.shippingAddress.phone}</p>
              </div>

              <!-- Order Items Table -->
              <h4 style="color: #333; margin-bottom: 15px;">🛍️ Your Items (${orderData.items.length})</h4>
              <table style="width: 100%; border-collapse: collapse; background: white; border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.1);">
                <thead>
                  <tr style="background: #f8f9fa;">
                    <th style="padding: 15px 12px; text-align: left; font-weight: 600;">Item</th>
                    <th style="padding: 15px 12px; text-align: right; font-weight: 600;">Price</th>
                  </tr>
                </thead>
                <tbody>
                  ${orderData.items.map(item => `
                    <tr style="border-bottom: 1px solid #eee;">
                      <td style="padding: 15px 12px; vertical-align: top;">
                        <div style="font-weight: 500; margin-bottom: 5px;">${item.name}</div>
                        ${item.color ? `<div style="color: #666; font-size: 14px;">Color: ${item.color}</div>` : ''}
                        ${item.size ? `<div style="color: #666; font-size: 14px;">Size: ${item.size}</div>` : ''}
                        <div style="color: #666; font-size: 14px;">Qty: ${item.quantity}</div>
                      </td>
                      <td style="padding: 15px 12px; text-align: right; font-weight: 500;">
                        ₹${(item.price * item.quantity).toFixed(2)}
                      </td>
                    </tr>
                  `).join('')}
                </tbody>
              </table>

              <!-- Totals -->
              <div style="margin-top: 25px; padding: 20px; background: #f8f9fa; border-radius: 8px;">
                <div style="display: grid; grid-template-columns: 1fr auto; gap: 10px; font-size: 14px;">
                  <span>Subtotal:</span><span>₹${orderData.subtotal}</span>
                  <span>Shipping:</span><span>₹${orderData.shipping}</span>
                  <span>Tax:</span><span>₹${orderData.tax}</span>
                  ${orderData.discount !== '0.00' ? `<span>Discount:</span><span>-₹${orderData.discount}</span>` : ''}
                  <div style="grid-column: 1 / -1; border-top: 2px solid #333; padding-top: 10px; font-size: 18px; font-weight: bold;">
                    Total: ₹${orderData.total}
                  </div>
                </div>
              </div>

              <!-- Next Steps -->
              <div style="margin-top: 30px; padding: 20px; background: ${isSuccess ? '#d4edda' : '#f8d7da'}; border: 1px solid ${isSuccess ? '#c3e6cb' : '#f5c6cb'}; border-radius: 8px;">
                <h4 style="margin-top: 0; color: ${isSuccess ? '#155724' : '#721c24'};">🚚 Next Steps</h4>
                <ul style="color: ${isSuccess ? '#155724' : '#721c24'}; padding-left: 20px; margin: 10px 0;">
                  ${isSuccess
          ? `
                      <li>✅ Your order is confirmed and payment processed</li>
                      <li>📦 Ships in 1-2 business days</li>
                      <li>📱 Track anytime: My Account → Orders</li>
                      `
          : `
                      <li>❌ Payment failed - please try again in My Account</li>
              
                      <li>📧 Contact support if you have billing issues</li>
                      `
        }
                </ul>
              </div>
            </div>

            <!-- Footer -->
            <div style="background: #333; color: white; padding: 25px; text-align: center;">
              <p style="margin: 0 0 15px 0; opacity: 0.8;">Need help? Reply to this email or contact <strong>support@yourstore.com</strong></p>
              <p style="margin: 0; font-size: 12px; opacity: 0.6;">© 2026 Your Store. All rights reserved.</p>
            </div>
          </div>
        </div>
      `
    };

    return await this.transporter.sendMail(mailOptions);
  }
}

module.exports = new EmailService();
