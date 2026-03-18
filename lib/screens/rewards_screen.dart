// rewards_screen.dart - Diseño claro moderno
import 'package:flutter/material.dart';
import '../main.dart';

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

class RewardsScreen extends StatefulWidget {
  final int userPoints;
  final Function(int) onPointsUpdate;
  const RewardsScreen(
      {super.key, required this.userPoints, required this.onPointsUpdate});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  List<Map<String, dynamic>> _rewards = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRewards();
  }

  Future<void> _loadRewards() async {
    try {
      final data = await supabase
          .from('rewards')
          .select()
          .eq('activa', true)
          .order('points_cost');
      setState(() {
        _rewards = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      // Fallback con datos de ejemplo
      setState(() {
        _rewards = [
          {'id': '1', 'nombre': 'Descuento 10%', 'emoji': '🎉', 'points_cost': 50, 'category': 'Descuento'},
          {'id': '2', 'nombre': 'Burger Gratis', 'emoji': '🍔', 'points_cost': 100, 'category': 'Comida'},
          {'id': '3', 'nombre': 'Bebida Gratis', 'emoji': '🥤', 'points_cost': 30, 'category': 'Bebida'},
          {'id': '4', 'nombre': 'Delivery Gratis', 'emoji': '🛵', 'points_cost': 40, 'category': 'Servicio'},
        ];
      });
    }
  }

  int _getLevel() {
    if (widget.userPoints >= 500) return 5;
    if (widget.userPoints >= 300) return 4;
    if (widget.userPoints >= 150) return 3;
    if (widget.userPoints >= 50) return 2;
    return 1;
  }

  String _getLevelEmoji() {
    final level = _getLevel();
    switch (level) {
      case 5:
        return '👑';
      case 4:
        return '💎';
      case 3:
        return '🥇';
      case 2:
        return '🥈';
      default:
        return '🥉';
    }
  }

  Color _getLevelColor() {
    final level = _getLevel();
    switch (level) {
      case 5:
        return kOrange;
      case 4:
        return Colors.purple;
      case 3:
        return kGold;
      case 2:
        return kTeal;
      default:
        return kTextGrey;
    }
  }

  int _getNextLevelPoints() {
    final level = _getLevel();
    if (level == 5) return 500;
    if (level == 4) return 500;
    if (level == 3) return 300;
    if (level == 2) return 150;
    return 50;
  }

  @override
  Widget build(BuildContext context) {
    final level = _getLevel();
    final levelColor = _getLevelColor();
    final nextLevel = _getNextLevelPoints();
    final progress = widget.userPoints / nextLevel;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kWhite,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          '⭐ Mis Puntos',
          style: TextStyle(
            color: kTextDark,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: kOrange))
          : RefreshIndicator(
              onRefresh: _loadRewards,
              color: kOrange,
              backgroundColor: kWhite,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Level card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: kWhite,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              _getLevelEmoji(),
                              style: const TextStyle(fontSize: 40),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nivel $level',
                                    style: TextStyle(
                                      color: levelColor,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20,
                                    ),
                                  ),
                                  Text(
                                    '${widget.userPoints} puntos',
                                    style: const TextStyle(
                                      color: kTextGrey,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${widget.userPoints}/$nextLevel pts',
                              style: const TextStyle(
                                color: kTextGrey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            backgroundColor: kBorder,
                            valueColor: AlwaysStoppedAnimation<Color>(levelColor),
                            minHeight: 10,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          level < 5
                              ? '${nextLevel - widget.userPoints} pts más para el siguiente nivel'
                              : '¡Nivel máximo alcanzado! 🎉',
                          style: const TextStyle(
                            color: kTextGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Rewards section
                  Row(
                    children: [
                      const Text(
                        'Canjear puntos',
                        style: TextStyle(
                          color: kTextDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: kGold.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star, color: kGold, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.userPoints}',
                              style: const TextStyle(
                                color: kGold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Rewards list
                  ..._rewards.map((r) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: kWhite,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Text(
                              r['emoji'] ?? '⭐',
                              style: const TextStyle(fontSize: 36),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r['nombre'],
                                    style: const TextStyle(
                                      color: kTextDark,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    '${r['category']}',
                                    style: const TextStyle(
                                      color: kTextGrey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: kGold.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.star,
                                          color: kGold, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${r['points_cost']}',
                                        style: const TextStyle(
                                          color: kGold,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: widget.userPoints >=
                                          (r['points_cost'] as num)
                                      ? () {
                                          widget.onPointsUpdate(
                                              widget.userPoints -
                                                  (r['points_cost'] as int));
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  '¡${r['nombre']} canjeado! 🎉'),
                                              backgroundColor: kGreen,
                                            ),
                                          );
                                        }
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kOrange,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'Canjear',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )),

                  if (_rewards.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          const SizedBox(height: 40),
                          Icon(
                            Icons.card_giftcard,
                            size: 80,
                            color: kTextGrey.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No hay recompensas disponibles',
                            style: TextStyle(
                              color: kTextGrey,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
