const mongoose = require('mongoose');

const productSchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Product name is required'],
    trim: true,
    maxlength: [100, 'Product name cannot exceed 100 characters']
  },
  price: {
    type: Number,
    required: [true, 'Price is required'],
    min: [0, 'Price cannot be negative']
  },
  category: {
    type: String,
    required: [true, 'Category is required'],
    enum: ['electronics', 'clothing', 'books', 'food', 'other'],
    default: 'other'
  },
  imageUrl: {
    type: String,
    default: 'https://via.placeholder.com/300x200?text=No+Image'
  },
  createdBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  }
}, {
  timestamps: true
});

// Indexes for optimized queries
productSchema.index({ name: 'text' });
productSchema.index({ category: 1 });
productSchema.index({ name: 1, category: 1 });

module.exports = mongoose.model('Product', productSchema);