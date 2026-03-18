import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  final client = Supabase.instance.client;

  // Error handling
  String getErrorMessage(dynamic error) {
    if (error is AuthException) {
      switch (error.message) {
        case 'Invalid login credentials':
          return 'Credenciales incorrectas';
        case 'Email not confirmed':
          return 'Por favor confirma tu email';
        case 'User already registered':
          return 'Este email ya está registrado';
        case 'Password should be at least 6 characters':
          return 'La contraseña debe tener al menos 6 caracteres';
        default:
          return 'Error de autenticación: ${error.message}';
      }
    } else if (error.toString().contains('PostgException')) {
      return 'Error en la base de datos: ${error.toString()}';
    } else {
      return 'Error inesperado: ${error.toString()}';
    }
  }

  // Data validation helpers
  bool isValidProfile(Map<String, dynamic>? data) {
    if (data == null) return false;
    return data.containsKey('id') &&
        data.containsKey('balance') &&
        data.containsKey('points');
  }

  bool isValidProduct(Map<String, dynamic>? data) {
    if (data == null) return false;
    return data.containsKey('id') &&
        data.containsKey('nombre') &&
        data.containsKey('precio') &&
        data.containsKey('disponible');
  }

  bool isValidOrder(Map<String, dynamic>? data) {
    if (data == null) return false;
    return data.containsKey('id') &&
        data.containsKey('user_id') &&
        data.containsKey('total');
  }

  // Safe database operations with error handling
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      final data =
          await client.from('profiles').select().eq('id', userId).single();

      return isValidProfile(data) ? data : null;
    } catch (e) {
      debugPrint('Error getting profile: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getProducts() async {
    try {
      final data = await client
          .from('products')
          .select('*, categories(nombre)')
          .eq('disponible', true);

      return List<Map<String, dynamic>>.from(data)
          .where((product) => isValidProduct(product))
          .toList();
    } catch (e) {
      debugPrint('Error getting products: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final data = await client
          .from('categories')
          .select()
          .eq('activa', true)
          .order('orden');

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('Error getting categories: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getOrders(String userId) async {
    try {
      final data = await client
          .from('orders')
          .select('*, order_items(*)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(data)
          .where((order) => isValidOrder(order))
          .toList();
    } catch (e) {
      debugPrint('Error getting orders: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getRewards() async {
    try {
      final data = await client
          .from('rewards')
          .select()
          .eq('activa', true)
          .order('points_cost');

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('Error getting rewards: $e');
      return [];
    }
  }

  Future<bool> updateUserBalance(
      String userId, double newBalance, int newPoints) async {
    try {
      await client.from('profiles').update({
        'balance': newBalance,
        'points': newPoints,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);
      return true;
    } catch (e) {
      debugPrint('Error updating balance: $e');
      return false;
    }
  }

  Future<bool> redeemReward(
      String userId, String rewardId, int pointsCost) async {
    try {
      // Get current user points
      final profile = await getProfile(userId);
      if (profile == null || (profile['points'] as int) < pointsCost) {
        return false;
      }

      // Start transaction
      final newPoints = (profile['points'] as int) - pointsCost;

      // Update user points
      final balanceUpdated = await updateUserBalance(
          userId, (profile['balance'] as num).toDouble(), newPoints);

      if (!balanceUpdated) return false;

      // Record redemption
      await client.from('rewards_history').insert({
        'user_id': userId,
        'reward_id': rewardId,
        'points_spent': pointsCost,
        'created_at': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      debugPrint('Error redeeming reward: $e');
      return false;
    }
  }

  Future<bool> createOrder(
      String userId, List<Map<String, dynamic>> items, double total) async {
    try {
      // Create order
      final orderResponse = await client.from('orders').insert({
        'user_id': userId,
        'total': total,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      }).select();

      if (orderResponse.isEmpty) return false;

      final orderId = orderResponse.first['id'];

      // Add order items
      final orderItems = items
          .map((item) => {
                'order_id': orderId,
                'product_id': item['id'],
                'quantity': item['quantity'],
                'price': item['precio'],
              })
          .toList();

      await client.from('order_items').insert(orderItems);

      return true;
    } catch (e) {
      debugPrint('Error creating order: $e');
      return false;
    }
  }
}
