// notifications_screen.dart - Diseño claro moderno
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
const Color kRed = Color(0xFFE63946);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> _notifications = [];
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
    _loadNotifications();
  }

  @override
  void dispose() {
    _listAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    setState(() => _loading = true);
    // Simular carga con datos de ejemplo
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _notifications = [
        {
          'id': '1',
          'title': '🎉 Nuevo descuento disponible',
          'message':
              'Obtén 20% de descuento en tu próxima compra. ¡Válido por 24 horas!',
          'type': 'promotion',
          'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
          'read': false,
          'imageUrl': null,
        },
        {
          'id': '2',
          'title': '📦 Pedido entregado',
          'message': 'Tu pedido #12345 ha sido entregado exitosamente.',
          'type': 'order',
          'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
          'read': false,
          'imageUrl': null,
        },
        {
          'id': '3',
          'title': '⭐ Puntos acumulados',
          'message': 'Has recibido 50 puntos por tu última compra.',
          'type': 'points',
          'timestamp': DateTime.now().subtract(const Duration(hours: 6)),
          'read': true,
          'imageUrl': null,
        },
        {
          'id': '4',
          'title': '🔔 Recordatorio',
          'message':
              'Tu saldo está bajo. Recarga tu cuenta para seguir disfrutando.',
          'type': 'reminder',
          'timestamp': DateTime.now().subtract(const Duration(days: 1)),
          'read': true,
          'imageUrl': null,
        },
      ];
      _loading = false;
    });
    _listAnimationController.forward();
  }

  void _markAsRead(String notificationId) {
    setState(() {
      final notification =
          _notifications.firstWhere((n) => n['id'] == notificationId);
      notification['read'] = true;
    });
    HapticFeedback.lightImpact();
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification['read'] = true;
      }
    });
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Todas las notificaciones marcadas como leídas'),
        backgroundColor: kGreen,
      ),
    );
  }

  void _deleteNotification(String notificationId) {
    setState(() {
      _notifications.removeWhere((n) => n['id'] == notificationId);
    });
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notificación eliminada'),
        backgroundColor: kOrange,
      ),
    );
  }

  void _clearAllNotifications() {
    setState(() {
      _notifications.clear();
    });
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Todas las notificaciones eliminadas'),
        backgroundColor: kOrange,
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Ahora';
    if (difference.inMinutes < 60) return 'Hace ${difference.inMinutes} min';
    if (difference.inHours < 24) return 'Hace ${difference.inHours} h';
    if (difference.inDays < 7) return 'Hace ${difference.inDays} d';
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'promotion':
        return Icons.local_offer;
      case 'offer':
        return Icons.discount;
      case 'order':
        return Icons.delivery_dining;
      case 'points':
        return Icons.stars;
      case 'reminder':
        return Icons.notifications;
      default:
        return Icons.info;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'promotion':
        return kOrange;
      case 'offer':
        return kGreen;
      case 'order':
        return kTeal;
      case 'points':
        return kGold;
      case 'reminder':
        return kRed;
      default:
        return kTextGrey;
    }
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification, int index) {
    final isUnread = !notification['read'];

    return AnimatedBuilder(
      animation: _listAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - _listAnimation.value) * 50),
          child: FadeTransition(
            opacity: _listAnimation,
            child: Dismissible(
              key: Key(notification['id']),
              direction: DismissDirection.endToStart,
              background: Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: kRed,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              onDismissed: (direction) =>
                  _deleteNotification(notification['id']),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isUnread ? kOrange.withValues(alpha: 0.05) : kWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isUnread ? kOrange.withValues(alpha: 0.2) : kBorder,
                    width: isUnread ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: _getNotificationColor(notification['type'])
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getNotificationIcon(notification['type']),
                            color: _getNotificationColor(notification['type']),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      notification['title'],
                                      style: TextStyle(
                                        color: kTextDark,
                                        fontSize: 14,
                                        fontWeight: isUnread
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (isUnread)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: kOrange,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notification['message'],
                                style: const TextStyle(
                                  color: kTextGrey,
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert,
                              color: kTextGrey, size: 20),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'mark_read',
                              child: Row(
                                children: [
                                  const Icon(Icons.mark_email_read, size: 18),
                                  const SizedBox(width: 8),
                                  Text(notification['read']
                                      ? 'Marcar como no leída'
                                      : 'Marcar como leída'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, size: 18, color: kRed),
                                  SizedBox(width: 8),
                                  Text('Eliminar',
                                      style: TextStyle(color: kRed)),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            switch (value) {
                              case 'mark_read':
                                _markAsRead(notification['id']);
                                break;
                              case 'delete':
                                _deleteNotification(notification['id']);
                                break;
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatTime(notification['timestamp']),
                          style: const TextStyle(
                            color: kTextGrey,
                            fontSize: 11,
                          ),
                        ),
                        if (isUnread)
                          GestureDetector(
                            onTap: () => _markAsRead(notification['id']),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: kOrange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Marcar como leída',
                                style: TextStyle(
                                  color: kOrange,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n['read']).length;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kWhite,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Notificaciones${unreadCount > 0 ? ' ($unreadCount)' : ''}',
          style: const TextStyle(
            color: kTextDark,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          if (_notifications.isNotEmpty)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: kTextDark),
              itemBuilder: (context) => [
                if (unreadCount > 0)
                  const PopupMenuItem(
                    value: 'mark_all_read',
                    child: Row(
                      children: [
                        Icon(Icons.mark_email_read, size: 18),
                        SizedBox(width: 8),
                        Text('Marcar todas como leídas'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Row(
                    children: [
                      Icon(Icons.clear_all, size: 18, color: kRed),
                      SizedBox(width: 8),
                      Text('Limpiar todo', style: TextStyle(color: kRed)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'mark_all_read':
                    _markAllAsRead();
                    break;
                  case 'clear_all':
                    _clearAllNotifications();
                    break;
                }
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kOrange))
          : RefreshIndicator(
              onRefresh: _loadNotifications,
              color: kOrange,
              backgroundColor: kWhite,
              child: _notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 80,
                            color: kTextGrey.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No tienes notificaciones',
                            style: TextStyle(
                              color: kTextGrey,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Las notificaciones aparecerán aquí',
                            style: TextStyle(
                              color: kTextGrey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _notifications.length,
                      itemBuilder: (context, index) {
                        return _buildNotificationCard(
                            _notifications[index], index);
                      },
                    ),
            ),
    );
  }
}
