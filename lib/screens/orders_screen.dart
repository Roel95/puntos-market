// orders_screen.dart - Diseño claro moderno
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

// Colores del tema claro
const Color kBackground = Color(0xFFE8F5E9);
const Color kWhite = Color(0xFFFFFFFF);
const Color kOrange = Color(0xFFFF6B35);
const Color kTextDark = Color(0xFF1A1A2E);
const Color kTextGrey = Color(0xFF9E9E9E);
const Color kBorder = Color(0xFFE0E0E0);
const Color kGold = Color(0xFFFFB800);
const Color kGreen = Color(0xFF4CAF50);
const Color kTeal = Color(0xFF4ECDC4);
const Color kYellow = Color(0xFFF4A261);
const Color kRed = Color(0xFFE63946);

// Colores de estado
const Color kPending = Color(0xFFE9C46A); // Amarillo - Pendiente
const Color kPreparing = Color(0xFFFF6B35); // Naranja - Preparando
const Color kReady = Color(0xFF2A9D8F); // Teal - Listo
const Color kDelivered = Color(0xFF4CAF50); // Verde - Entregado
const Color kCancelled = Color(0xFFE63946); // Rojo - Cancelado

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> _orders = [];
  bool _loading = true;
  late AnimationController _listAnimationController;
  late Animation<double> _listAnimation;

  @override
  void initState() {
    super.initState();
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _listAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _listAnimationController, curve: Curves.easeOut),
    );
    _loadOrders();
  }

  @override
  void dispose() {
    _listAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    setState(() => _loading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final orders = await Supabase.instance.client
            .from('orders')
            .select('*, items(*)')
            .eq('user_id', user.id)
            .order('created_at', ascending: false);

        setState(() {
          _orders = orders
              .map<Map<String, dynamic>>((order) => {
                    ...order,
                    'status': order['status'] ?? 'pending',
                  })
              .toList();
          _loading = false;
        });
        _listAnimationController.forward();
      }
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar pedidos: $e'),
            backgroundColor: kRed,
          ),
        );
      }
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return kPending;
      case 'preparing':
        return kPreparing;
      case 'ready':
        return kReady;
      case 'delivered':
        return kDelivered;
      case 'cancelled':
        return kCancelled;
      default:
        return kPending;
    }
  }

  String _statusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pendiente';
      case 'preparing':
        return 'Preparando';
      case 'ready':
        return 'Listo';
      case 'delivered':
        return 'Entregado';
      case 'cancelled':
        return 'Cancelado';
      default:
        return 'Pendiente';
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'Hoy, ${DateFormat('h:mm a').format(date)}';
      } else if (difference.inDays == 1) {
        return 'Ayer, ${DateFormat('h:mm a').format(date)}';
      } else if (difference.inDays < 7) {
        return '${DateFormat('EEEE').format(date)}, ${DateFormat('h:mm a').format(date)}';
      } else {
        return DateFormat('d MMMM, h:mm a').format(date);
      }
    } catch (e) {
      return 'Fecha desconocida';
    }
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kWhite,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => DraggableScrollableSheet(
        maxChildSize: 0.9,
        initialChildSize: 0.7,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pedido #${(order['id'] as String).substring(0, 8)}',
                    style: const TextStyle(
                      color: kTextDark,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: kTextGrey),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _statusColor(order['status']).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color:
                          _statusColor(order['status']).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      color: _statusColor(order['status']),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _statusText(order['status']),
                      style: TextStyle(
                        color: _statusColor(order['status']),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Items del pedido',
                style: TextStyle(
                  color: kTextDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: (order['items'] as List?)?.length ?? 0,
                  itemBuilder: (context, index) {
                    final item = (order['items'] as List)[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: kOrange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.restaurant,
                              color: kOrange,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['nombre'] ?? 'Producto',
                                  style: const TextStyle(
                                    color: kTextDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Cantidad: ${item['quantity'] ?? 1}',
                                  style: const TextStyle(
                                    color: kTextGrey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '\$${(item['precio'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                            style: const TextStyle(
                              color: kOrange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Subtotal',
                          style: TextStyle(color: kTextGrey),
                        ),
                        Text(
                          '\$${(order['subtotal'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(color: kTextGrey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Envío',
                          style: TextStyle(color: kTextGrey),
                        ),
                        Text(
                          '\$${(order['delivery_fee'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(color: kTextGrey),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            color: kTextDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '\$${(order['total'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(
                            color: kOrange,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    if (order['points_earned'] != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Puntos ganados',
                            style: TextStyle(color: kGold),
                          ),
                          Text(
                            '+${order['points_earned']}',
                            style: const TextStyle(
                              color: kGold,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // TODO: Implementar "Volver a pedir"
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Volver a pedir',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showOrderDetails(order),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pedido #${(order['id'] as String).substring(0, 8).toUpperCase()}',
                      style: const TextStyle(
                        color: kTextDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor(order['status'])
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _statusColor(order['status'])
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        _statusText(order['status']),
                        style: TextStyle(
                          color: _statusColor(order['status']),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _formatDate(order['created_at']),
                  style: const TextStyle(
                    color: kTextGrey,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: kOrange,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${(order['items'] as List?)?.length ?? 0} items',
                      style: const TextStyle(
                        color: kTextGrey,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    if (order['points_earned'] != null) ...[
                      const Icon(
                        Icons.star,
                        color: kGold,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+${order['points_earned']} pts',
                        style: const TextStyle(
                          color: kGold,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Text(
                      '\$${(order['total'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                      style: const TextStyle(
                        color: kOrange,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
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
              Icons.receipt_long_outlined,
              color: kOrange,
              size: 60,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No tienes pedidos aún',
            style: TextStyle(
              color: kTextDark,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tu historial de pedidos aparecerá aquí',
            style: TextStyle(
              color: kTextGrey,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kOrange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
                vertical: 16,
              ),
            ),
            child: const Text(
              'Explorar productos',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kWhite,
        elevation: 0,
        title: const Text(
          'Mis Pedidos',
          style: TextStyle(
            color: kTextDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: kTextDark),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        color: kOrange,
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: kOrange),
              )
            : _orders.isEmpty
                ? _buildEmptyState()
                : FadeTransition(
                    opacity: _listAnimation,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      itemCount: _orders.length,
                      itemBuilder: (context, index) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.3),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: _listAnimationController,
                            curve: Interval(
                              0.1 * index,
                              0.5 + 0.1 * index,
                              curve: Curves.easeOut,
                            ),
                          )),
                          child: _buildOrderCard(_orders[index]),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
}
