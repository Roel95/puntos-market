// home_screen.dart - Rediseño basado en imagen de referencia
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import 'cart_screen.dart';

// Colores del tema basado en imagen de referencia
const Color kBackground = Color(0xFFE8F5E9);
const Color kWhite = Color(0xFFFFFFFF);
const Color kBorder = Color(0xFFE0E0E0);
const Color kTextDark = Color(0xFF1A1A2E);
const Color kTextGrey = Color(0xFF9E9E9E);
const Color kOrange = Color(0xFFFF6B35);
const Color kGreen = Color(0xFF4CAF50);
const Color kGold = Color(0xFFFFB800);

class HomeScreen extends StatefulWidget {
  final double balance;
  final int userPoints;
  final Function(double, int) onBalanceUpdate;
  final String? userAvatarUrl;
  final VoidCallback? onNavigateToProfile;
  final Function(String)? onAvatarUpdate;

  const HomeScreen({
    super.key,
    required this.balance,
    required this.userPoints,
    required this.onBalanceUpdate,
    this.userAvatarUrl,
    this.onNavigateToProfile,
    this.onAvatarUpdate,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _products = [];
  final List<Map<String, dynamic>> _cart = [];
  Set<String> _favorites = {};
  String _selectedCategory = 'Hamburguesas';
  String _selectedSortOption = 'popular';
  bool _loading = true;
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadFavorites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _products = [
        {
          'id': '1',
          'nombre': 'Hamburguesa Clásica',
          'descripcion': 'Deliciosa hamburguesa de res con vegetales frescos',
          'precio': 8.20,
          'rating': 4.6,
          'tiempo': '20-25',
          'distancia': '2.5',
          'imagen':
              'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
          'categoria': 'Hamburguesas',
          'restaurant': 'Burger Bang',
        },
        {
          'id': '2',
          'nombre': 'Pizza Margarita',
          'descripcion': 'Pizza italiana clásica con tomate y queso',
          'precio': 12.50,
          'rating': 4.8,
          'tiempo': '25-30',
          'distancia': '3.2',
          'imagen':
              'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=400',
          'categoria': 'Pizzas',
          'restaurant': 'Pizza Palace',
        },
        {
          'id': '3',
          'nombre': 'Alitas de Pollo',
          'descripcion': 'Alitas de pollo picantes con salsa',
          'precio': 9.80,
          'rating': 4.5,
          'tiempo': '15-20',
          'distancia': '1.8',
          'imagen':
              'https://images.unsplash.com/photo-1562967914-608f82629710?w=400',
          'categoria': 'Pollo',
          'restaurant': 'Wing Stop',
        },
        {
          'id': '4',
          'nombre': 'Lomo Saltado',
          'descripcion':
              'Lomo saltado tradicional peruano con carne, cebolla y tomate',
          'precio': 24.90,
          'rating': 4.9,
          'tiempo': '25-30',
          'distancia': '2.0',
          'imagen':
              'https://images.unsplash.com/photo-1600891964092-4316c288032e?w=400',
          'categoria': 'Carnes',
          'restaurant': 'Cuzco Grill',
        },
        {
          'id': '5',
          'nombre': 'Chaufa de Pollo Peruano',
          'descripcion': 'Arroz chaufa peruano con pollo y vegetales',
          'precio': 18.50,
          'rating': 4.6,
          'tiempo': '20-25',
          'distancia': '3.5',
          'imagen':
              'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=400',
          'categoria': 'Comida China',
          'restaurant': 'Chifa Peruano',
        },
        {
          'id': '6',
          'nombre': 'Ensalada César',
          'descripcion': 'Lechuga romana fresca con parmesano y crutones',
          'precio': 14.90,
          'rating': 4.4,
          'tiempo': '10-15',
          'distancia': '1.5',
          'imagen':
              'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
          'categoria': 'Ensaladas',
          'restaurant': 'Green Garden',
        },
        {
          'id': '7',
          'nombre': 'Suspiro Limeño',
          'descripcion':
              'Postre tradicional peruano con dulce de leche y merengue',
          'precio': 12.00,
          'rating': 4.8,
          'tiempo': '5-10',
          'distancia': '2.8',
          'imagen':
              'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=400',
          'categoria': 'Postres',
          'restaurant': 'Dulces Perú',
        },
        {
          'id': '8',
          'nombre': 'Inca Kola',
          'descripcion': 'La gaseosa dorada del Perú - bebida peruana',
          'precio': 5.00,
          'rating': 4.7,
          'tiempo': '5-10',
          'distancia': '1.0',
          'imagen':
              'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=400',
          'categoria': 'Bebidas',
          'restaurant': 'Bebidas Perú',
        },
      ];
      _loading = false;
    });
  }

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favorites = prefs.getStringList('favorites') ?? [];
      setState(() {
        _favorites = favorites.toSet();
      });
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    }
  }

  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('favorites', _favorites.toList());
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }
  }

  void _toggleFavorite(String productId) async {
    setState(() {
      if (_favorites.contains(productId)) {
        _favorites.remove(productId);
      } else {
        _favorites.add(productId);
      }
    });
    HapticFeedback.lightImpact();
    await _saveFavorites();
  }

  void _showCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(
          cart: _cart,
          onCartUpdate: (newCart) {
            setState(() {
              _cart.clear();
              _cart.addAll(newCart);
            });
          },
          balance: widget.balance,
          userPoints: widget.userPoints,
          onBalanceUpdate: widget.onBalanceUpdate,
        ),
      ),
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: 400,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtros',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: kTextDark,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Ordenar por:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: kTextDark,
              ),
            ),
            const SizedBox(height: 10),
            RadioGroup<String>(
              groupValue: _selectedSortOption,
              onChanged: (newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedSortOption = newValue;
                  });
                  Navigator.pop(context);
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Radio<String>(
                    value: 'popular',
                    groupValue: _selectedSortOption,
                    onChanged: (value) {
                      setState(() {
                        _selectedSortOption = value ?? 'popular';
                      });
                    },
                  ),
                  const Text('Más popular'),
                  const SizedBox(height: 8),
                  Radio<String>(
                    value: 'price_low',
                    groupValue: _selectedSortOption,
                    onChanged: (value) {
                      setState(() {
                        _selectedSortOption = value ?? 'price_low';
                      });
                    },
                  ),
                  const Text('Precio: Menor a mayor'),
                  const SizedBox(height: 8),
                  Radio<String>(
                    value: 'price_high',
                    groupValue: _selectedSortOption,
                    onChanged: (value) {
                      setState(() {
                        _selectedSortOption = value ?? 'price_high';
                      });
                    },
                  ),
                  const Text('Precio: Mayor a menor'),
                ],
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kOrange),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(color: kOrange),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kOrange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Aplicar',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAllCategories() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: 500,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Todas las Categorías',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: kTextDark,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: [
                  _buildCategoryGridItem('Hamburguesas',
                      'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=200'),
                  _buildCategoryGridItem('Pizzas',
                      'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=200'),
                  _buildCategoryGridItem('Carnes',
                      'https://images.unsplash.com/photo-1600891964092-4316c288032e?w=200'),
                  _buildCategoryGridItem('Pollo',
                      'https://images.unsplash.com/photo-1562967914-608f82629710?w=200'),
                  _buildCategoryGridItem('Postres',
                      'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=200'),
                  _buildCategoryGridItem('Ensaladas',
                      'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=200'),
                  _buildCategoryGridItem('Comida China',
                      'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=200'),
                  _buildCategoryGridItem('Bebidas',
                      'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=200'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGridItem(String name, String imageUrl) {
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = name);
        Navigator.pop(context);
      },
      child: Container(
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
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kTextDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart(Map<String, dynamic> product) {
    setState(() {
      final existingIndex =
          _cart.indexWhere((item) => item['id'] == product['id']);
      if (existingIndex >= 0) {
        _cart[existingIndex]['quantity']++;
      } else {
        _cart.add({
          ...product,
          'quantity': 1,
          'price': (product['precio'] as num?)?.toDouble() ?? 0.0,
        });
      }
    });

    HapticFeedback.lightImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product['nombre']} agregado al carrito'),
        backgroundColor: kGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredProducts {
    return _products.where((product) {
      final matchesCategory = _selectedCategory == 'All' ||
          product['categoria'] == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          product['nombre']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: kOrange))
            : RefreshIndicator(
                onRefresh: _loadData,
                color: kOrange,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _buildHeader(),
                    ),
                    SliverToBoxAdapter(
                      child: _buildSearchBar(),
                    ),
                    SliverToBoxAdapter(
                      child: _buildPromotionalBanner(),
                    ),
                    SliverToBoxAdapter(
                      child: _buildCategories(),
                    ),
                    SliverToBoxAdapter(
                      child: _buildPopularSection(),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.all(20),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index >= _filteredProducts.length) {
                              return null;
                            }
                            final product = _filteredProducts[index];
                            return _buildProductCard(product);
                          },
                          childCount: _filteredProducts.length,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      color: kBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: kOrange, size: 20),
              const SizedBox(width: 8),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Entregar en',
                    style: TextStyle(
                      color: kTextGrey,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'Calle Principal #123',
                    style: TextStyle(
                      color: kTextDark,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Carrito
              Stack(
                children: [
                  IconButton(
                    onPressed: _showCart,
                    icon: const Icon(Icons.shopping_cart, color: kTextDark),
                  ),
                  if (_cart.isNotEmpty)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: kOrange,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            _cart.length.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              // Avatar
              GestureDetector(
                onTap: () {
                  // Navigate to profile using callback
                  widget.onNavigateToProfile?.call();
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: kOrange,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: ClipOval(
                    child: widget.userAvatarUrl != null &&
                            widget.userAvatarUrl!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: widget.userAvatarUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: kOrange,
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: kOrange,
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          )
                        : Container(
                            color: kOrange,
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Tus Favoritos\nRecién Preparados',
            style: TextStyle(
              color: kTextDark,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Icon(Icons.search, color: kTextGrey, size: 22),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
              decoration: const InputDecoration(
                hintText: 'Buscar...',
                hintStyle: TextStyle(color: kTextGrey, fontSize: 16),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 16),
              ),
              style: const TextStyle(color: kTextDark, fontSize: 16),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: kOrange,
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              onPressed: _showFilters,
              icon: const Icon(Icons.tune, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionalBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      height: 140,
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: kOrange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '40% descuento',
                      style: TextStyle(
                        color: kOrange,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Ordena un combo\ncon descuento',
                    style: TextStyle(
                      color: kTextDark,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('¡Promoción aplicada!'),
                          backgroundColor: kGreen,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Ordenar Ahora',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.horizontal(right: Radius.circular(20)),
              child: Image.network(
                'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
                height: 140,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Categorías',
                style: TextStyle(
                  color: kTextDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _showAllCategories,
                child: const Text(
                  'Ver Todo',
                  style: TextStyle(
                    color: kOrange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildCategoryItem(
                    'Hamburguesas',
                    'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=100',
                    true),
                _buildCategoryItem(
                    'Pizzas',
                    'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=100',
                    false),
                _buildCategoryItem(
                    'Carnes',
                    'https://images.unsplash.com/photo-1600891964092-4316c288032e?w=100',
                    false),
                _buildCategoryItem(
                    'Pollo',
                    'https://images.unsplash.com/photo-1562967914-608f82629710?w=100',
                    false),
                _buildCategoryItem(
                    'Postres',
                    'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=100',
                    false),
                _buildCategoryItem(
                    'Ensaladas',
                    'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=100',
                    false),
                _buildCategoryItem(
                    'Comida China',
                    'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=100',
                    false),
                _buildCategoryItem(
                    'Bebidas',
                    'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=100',
                    false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String name, String imageUrl, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = name);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: isSelected ? kOrange : kWhite,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 70,
              child: Text(
                name,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? kOrange : kTextGrey,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Comida Popular',
            style: TextStyle(
              color: kTextDark,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'Ver Todo',
              style: TextStyle(
                color: kOrange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final isFavorite = _favorites.contains(product['id']);

    return GestureDetector(
      onTap: () => _showProductDetails(product),
      child: Container(
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: kBackground,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                        bottom: Radius.circular(8),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                        bottom: Radius.circular(8),
                      ),
                      child: product['image'] != null
                          ? CachedNetworkImage(
                              imageUrl: product['image'],
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: kBackground,
                                child: const Icon(
                                  Icons.restaurant,
                                  color: kOrange,
                                  size: 40,
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: kBackground,
                                child: const Icon(
                                  Icons.restaurant,
                                  color: kOrange,
                                  size: 40,
                                ),
                              ),
                            )
                          : Container(
                              color: kBackground,
                              child: const Icon(
                                Icons.restaurant,
                                color: kOrange,
                                size: 40,
                              ),
                            ),
                    ),
                  ),
                  // Favorite Button
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => _toggleFavorite(product['id']),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? kRed : kTextGrey,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Product Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['nombre'] ?? 'Producto',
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
                      product['descripcion'] ?? '',
                      style: const TextStyle(
                        color: kTextGrey,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: kOrange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.access_time,
                                color: kOrange,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${product['tiempo']} min',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: kTextGrey,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '\$${(product['precio'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(
                            color: kOrange,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Add to Cart Button
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton.icon(
                        onPressed: () => _addToCart(product),
                        icon: const Icon(Icons.add_shopping_cart, size: 18),
                        label: const Text('Agregar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kOrange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProductDetails(Map<String, dynamic> product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          product: product,
          onAddToCart: () => _addToCart(product),
          onToggleFavorite: () => _toggleFavorite(product['id']),
          isFavorite: _favorites.contains(product['id']),
        ),
      ),
    );
  }
}

// Product Detail Screen
class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onAddToCart;
  final VoidCallback onToggleFavorite;
  final bool isFavorite;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAddToCart,
    required this.onToggleFavorite,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    int quantity = 1;

    return Scaffold(
      backgroundColor: kBackground,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 300,
            child: Image.network(
              product['imagen'],
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: kTextDark),
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: IconButton(
                    onPressed: onToggleFavorite,
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? kOrange : kTextDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 260,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: kWhite,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['nombre'],
                      style: const TextStyle(
                        color: kTextDark,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.star, color: kGold, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          product['rating'].toString(),
                          style: const TextStyle(
                            color: kTextDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 20),
                        const Icon(Icons.access_time,
                            color: kTextGrey, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '${product['tiempo']} min',
                          style: const TextStyle(color: kTextGrey),
                        ),
                        const SizedBox(width: 20),
                        const Icon(Icons.location_on,
                            color: kTextGrey, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '${product['distancia']} km',
                          style: const TextStyle(color: kTextGrey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Descripción',
                      style: TextStyle(
                        color: kTextDark,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product['descripcion'],
                      style: const TextStyle(
                        color: kTextGrey,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        const Text(
                          'Cantidad',
                          style: TextStyle(
                            color: kTextDark,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        StatefulBuilder(
                          builder: (context, setState) {
                            return Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (quantity > 1) {
                                      setState(() => quantity--);
                                    }
                                  },
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: kBackground,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Icon(Icons.remove,
                                        color: kTextDark),
                                  ),
                                ),
                                Container(
                                  width: 60,
                                  alignment: Alignment.center,
                                  child: Text(
                                    quantity.toString(),
                                    style: const TextStyle(
                                      color: kTextDark,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(() => quantity++);
                                  },
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: kOrange,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Icon(Icons.add,
                                        color: Colors.white),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kWhite,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            color: kTextGrey,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '\$${(product['precio'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(
                            color: kTextDark,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        onAddToCart();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Agregar al Carrito',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
