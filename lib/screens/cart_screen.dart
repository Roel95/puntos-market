// cart_screen.dart - Shopping Cart Screen
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Colores del tema
const Color kBackground = Color(0xFFE8F5E9);
const Color kWhite = Color(0xFFFFFFFF);
const Color kOrange = Color(0xFFFF6B35);
const Color kTextDark = Color(0xFF1A1A2E);
const Color kTextGrey = Color(0xFF9E9E9E);
const Color kBorder = Color(0xFFE0E0E0);
const Color kGreen = Color(0xFF4CAF50);
const Color kRed = Color(0xFFE63946);
const Color kGold = Color(0xFFFFB800);

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cart;
  final Function(List<Map<String, dynamic>>) onCartUpdate;
  final double balance;
  final int userPoints;
  final Function(double, int) onBalanceUpdate;

  const CartScreen({
    super.key,
    required this.cart,
    required this.onCartUpdate,
    required this.balance,
    required this.userPoints,
    required this.onBalanceUpdate,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late List<Map<String, dynamic>> _cart;
  double get _subtotal {
    return _cart.fold<double>(
      0,
      (sum, item) =>
          sum + ((item['price'] as num).toDouble() * (item['quantity'] as int)),
    );
  }

  double get _deliveryFee => _subtotal > 0 ? 5.0 : 0.0;
  double get _total => _subtotal + _deliveryFee;

  @override
  void initState() {
    super.initState();
    _cart = List.from(widget.cart);
  }

  void _updateQuantity(int index, int newQuantity) {
    if (newQuantity <= 0) {
      _removeItem(index);
    } else {
      setState(() {
        _cart[index]['quantity'] = newQuantity;
      });
      widget.onCartUpdate(_cart);
    }
  }

  void _removeItem(int index) {
    HapticFeedback.lightImpact();
    setState(() {
      _cart.removeAt(index);
    });
    widget.onCartUpdate(_cart);
  }

  void _clearCart() {
    HapticFeedback.mediumImpact();
    setState(() {
      _cart.clear();
    });
    widget.onCartUpdate(_cart);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Carrito vaciado'),
        backgroundColor: kGreen,
      ),
    );
  }

  void _usePoints() {
    if (widget.userPoints >= 100 && _total > 0) {
      final pointsToUse = (widget.userPoints ~/ 100) * 100;
      final discount = pointsToUse / 10; // 100 puntos = $10

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Usar Puntos'),
          content: Text(
              '¿Usar $pointsToUse puntos para un descuento de \$${discount.toStringAsFixed(2)}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onBalanceUpdate(
                    widget.balance - discount, widget.userPoints - pointsToUse);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        '\$${discount.toStringAsFixed(2)} de descuento aplicado'),
                    backgroundColor: kGreen,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: kOrange),
              child: const Text('Usar'),
            ),
          ],
        ),
      );
    }
  }

  void _checkout() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El carrito está vacío'),
          backgroundColor: kRed,
        ),
      );
      return;
    }

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      // Store context before async operations
      final currentContext = context;

      // Create order in database
      final orderData = {
        'user_id': user.id,
        'items': _cart,
        'subtotal': _subtotal,
        'delivery_fee': _deliveryFee,
        'total': _total,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      };

      final order = await Supabase.instance.client
          .from('orders')
          .insert(orderData)
          .select();

      final orderId = order[0]['id'] as int;
      if (mounted) {
        showDialog(
          context: currentContext,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Pedido Confirmado'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Orden #$orderId'),
                const SizedBox(height: 8),
                Text('Total: \$${_total.toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                Text('Items: ${_cart.length}'),
                const SizedBox(height: 8),
                const Text('¡Pedido realizado con éxito!'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(currentContext),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }

      // Update balance and clear cart
      widget.onBalanceUpdate(widget.balance - _total, widget.userPoints);
      _clearCart();

      if (mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
          const SnackBar(
            content: Text('¡Pedido realizado con éxito!'),
            backgroundColor: kGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al procesar pedido: $e'),
            backgroundColor: kRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kWhite,
        elevation: 0,
        title: const Text(
          'Carrito de Compras',
          style: TextStyle(
            color: kTextDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (_cart.isNotEmpty)
            TextButton.icon(
              onPressed: _clearCart,
              icon: const Icon(Icons.delete_outline, color: kRed, size: 20),
              label: const Text('Vaciar', style: TextStyle(color: kRed)),
            ),
        ],
      ),
      body: _cart.isEmpty
          ? _buildEmptyCart()
          : Column(
              children: [
                Expanded(child: _buildCartList()),
                _buildCheckoutSection(),
              ],
            ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: kOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(60),
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              size: 60,
              color: kOrange,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Tu carrito está vacío',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: kTextDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Agrega productos para comenzar',
            style: TextStyle(
              fontSize: 14,
              color: kTextGrey,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Seguir Comprando'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _cart.length,
      itemBuilder: (context, index) {
        final item = _cart[index];
        return _buildCartItem(item, index);
      },
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Product Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: kBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: item['image'] != null
                  ? CachedNetworkImage(
                      imageUrl: item['image'],
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: kBackground,
                        child: const Icon(Icons.restaurant, color: kOrange),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: kBackground,
                        child: const Icon(Icons.restaurant, color: kOrange),
                      ),
                    )
                  : Container(
                      color: kBackground,
                      child: const Icon(Icons.restaurant, color: kOrange),
                    ),
            ),
          ),
          const SizedBox(width: 16),
          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['nombre'] ?? 'Producto',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: kTextDark,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${(item['price'] as num).toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: kOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                // Quantity Controls
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: kBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () =>
                                _updateQuantity(index, item['quantity'] - 1),
                            icon: const Icon(Icons.remove, size: 18),
                            color: kOrange,
                            padding: const EdgeInsets.all(4),
                          ),
                          Container(
                            width: 40,
                            alignment: Alignment.center,
                            child: Text(
                              '${item['quantity']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: kTextDark,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                _updateQuantity(index, item['quantity'] + 1),
                            icon: const Icon(Icons.add, size: 18),
                            color: kOrange,
                            padding: const EdgeInsets.all(4),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _removeItem(index),
                      icon: const Icon(Icons.delete_outline, color: kRed),
                      padding: const EdgeInsets.all(8),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Order Summary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal', style: TextStyle(color: kTextGrey)),
              Text('\$${_subtotal.toStringAsFixed(2)}',
                  style: const TextStyle(color: kTextDark)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Envío', style: TextStyle(color: kTextGrey)),
              Text('\$${_deliveryFee.toStringAsFixed(2)}',
                  style: const TextStyle(color: kTextDark)),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: kTextDark,
                ),
              ),
              Text(
                '\$${_total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: kOrange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Points Button
          if (widget.userPoints >= 100)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _usePoints,
                icon: const Icon(Icons.star),
                label: Text('Usar ${widget.userPoints} puntos'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: kGold),
                  foregroundColor: kGold,
                ),
              ),
            ),
          if (widget.userPoints >= 100) const SizedBox(height: 12),
          // Checkout Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _checkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: kGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                'Realizar Pedido',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
