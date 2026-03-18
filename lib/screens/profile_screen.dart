// profile_screen.dart - Diseño profesional completo
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
const Color kRed = Color(0xFFE63946);
const Color kTeal = Color(0xFF4ECDC4);
const Color kPurple = Color(0xFF9C27B0);

class ProfileScreen extends StatefulWidget {
  final double balance;
  final int userPoints;
  final Function(double, int) onBalanceUpdate;
  final Function() onSignOut;
  final Function(String)? onAvatarUpdate;

  const ProfileScreen({
    super.key,
    required this.balance,
    required this.userPoints,
    required this.onBalanceUpdate,
    required this.onSignOut,
    this.onAvatarUpdate,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  String nombre = 'Usuario';
  String email = '';
  String phone = '';
  String address = '';
  String? avatarUrl;
  bool _loading = true;
  bool _isUploadingImage = false;
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Stats
  int _totalOrders = 0;
  List<Map<String, dynamic>> _savedAddresses = [];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final response =
            await supabase.from('profiles').select().eq('id', user.id).single();

        // Load stats
        final orders = await supabase
            .from('orders')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false);

        setState(() {
          nombre = response['nombre'] ?? 'Usuario';
          email = user.email ?? '';
          phone = response['telefono'] ?? '';
          address = response['direccion'] ?? '';
          avatarUrl = response['avatar_url'];

          _nameController.text = nombre;
          _phoneController.text = phone;
          _addressController.text = address;
          _emailController.text = email;

          _totalOrders = orders.length;

          _savedAddresses = [
            if (address.isNotEmpty)
              {
                'id': '1',
                'label': 'Casa',
                'address': address,
                'isDefault': true,
              },
          ];

          _loading = false;
        });
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        await supabase.from('profiles').update({
          'nombre': _nameController.text.trim(),
          'telefono': _phoneController.text.trim(),
          'direccion': _addressController.text.trim(),
        }).eq('id', user.id);

        setState(() {
          nombre = _nameController.text.trim();
          phone = _phoneController.text.trim();
          address = _addressController.text.trim();
        });

        HapticFeedback.mediumImpact();
        _showSuccessSnackBar('Perfil actualizado exitosamente');
      }
    } catch (e) {
      _showErrorSnackBar('Error al guardar: $e');
    }
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() => _isUploadingImage = true);

        // Upload to Supabase Storage
        final fileBytes = await image.readAsBytes();
        final fileName =
            '${user.id}_avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';

        try {
          await supabase.storage.from('avatars').uploadBinary(
              fileName, fileBytes,
              fileOptions: const FileOptions(upsert: true));

          // Get public URL
          final imageUrl =
              supabase.storage.from('avatars').getPublicUrl(fileName);

          // Update profile with new avatar URL
          await supabase.from('profiles').update({
            'avatar_url': imageUrl,
          }).eq('id', user.id);

          // Notify HomeScreen about avatar change
          widget.onAvatarUpdate?.call(imageUrl);

          setState(() {
            avatarUrl = imageUrl;
            _isUploadingImage = false;
          });

          HapticFeedback.mediumImpact();
          _showSuccessSnackBar('Foto de perfil actualizada');
        } catch (e) {
          setState(() => _isUploadingImage = false);
          debugPrint('Error uploading image: $e');
          _showErrorSnackBar('Error al subir imagen: ${e.toString()}');
        }
      }
    } catch (e) {
      setState(() => _isUploadingImage = false);
      debugPrint('Error uploading image: $e');
      _showErrorSnackBar('Error al subir imagen: ${e.toString()}');
    }
  }

  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Text(message),
            ],
          ),
          backgroundColor: kGreen,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: kRed,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showEditProfileDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Editar Perfil',
                  style: TextStyle(
                    color: kTextDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: kTextGrey),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildTextField(
              controller: _nameController,
              label: 'Nombre',
              hint: 'Tu nombre completo',
              icon: Icons.person,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _phoneController,
              label: 'Teléfono',
              hint: 'Tu número de teléfono',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _addressController,
              label: 'Dirección',
              hint: 'Tu dirección de entrega',
              icon: Icons.location_on,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'Tu correo electrónico',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              enabled: false,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _saveProfile();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Guardar Cambios',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: kTextDark,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: kTextGrey),
            prefixIcon: Icon(icon, color: kOrange),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kOrange),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kBorder),
            ),
            filled: true,
            fillColor: enabled ? kWhite : kBackground,
          ),
        ),
      ],
    );
  }

  void _showRechargeBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Recargar Saldo',
                  style: TextStyle(
                    color: kTextDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: kTextGrey),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Selecciona un monto:',
              style: TextStyle(
                color: kTextDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: rechargeAmounts.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final amount = rechargeAmounts[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _processRecharge(amount);
                    },
                    child: Container(
                      width: 100,
                      decoration: BoxDecoration(
                        color: kOrange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: kOrange),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '\$$amount',
                            style: const TextStyle(
                              color: kOrange,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Recargar',
                            style: TextStyle(
                              color: kTextGrey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  List<int> get rechargeAmounts => [10, 25, 50, 100];

  void _processRecharge(int amount) {
    // Implementar lógica de recarga
    _showSuccessSnackBar('Recarga de \$$amount procesada');
    widget.onBalanceUpdate(widget.balance + amount, widget.userPoints);
  }

  void _showSettingsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Configuración',
                  style: TextStyle(
                    color: kTextDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: kTextGrey),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSettingTile(
              icon: Icons.notifications_outlined,
              title: 'Notificaciones',
              subtitle: 'Configurar alertas y sonidos',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('Configuración de notificaciones en desarrollo'),
                    backgroundColor: kOrange,
                  ),
                );
              },
            ),
            _buildSettingTile(
              icon: Icons.security_outlined,
              title: 'Seguridad',
              subtitle: 'Cambiar contraseña',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Configuración de seguridad en desarrollo'),
                    backgroundColor: kOrange,
                  ),
                );
              },
            ),
            _buildSettingTile(
              icon: Icons.language_outlined,
              title: 'Idioma',
              subtitle: 'Español',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Configuración de idioma en desarrollo'),
                    backgroundColor: kOrange,
                  ),
                );
              },
            ),
            _buildSettingTile(
              icon: Icons.help_outline,
              title: 'Ayuda y Soporte',
              subtitle: 'Preguntas frecuentes',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Centro de ayuda en desarrollo'),
                    backgroundColor: kOrange,
                  ),
                );
              },
            ),
            _buildSettingTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacidad',
              subtitle: 'Términos y políticas',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Políticas de privacidad en desarrollo'),
                    backgroundColor: kOrange,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: kWhite,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: kOrange, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: kTextDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: kTextGrey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: kTextGrey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddressesBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Direcciones Guardadas',
                  style: TextStyle(
                    color: kTextDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: kTextGrey),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_savedAddresses.isEmpty)
              const Center(
                child: Text(
                  'No hay direcciones guardadas',
                  style: TextStyle(color: kTextGrey),
                ),
              )
            else
              ..._savedAddresses.map((address) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: address['isDefault'] == true
                          ? Border.all(color: kOrange)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                address['label'],
                                style: const TextStyle(
                                  color: kTextDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                address['address'],
                                style: const TextStyle(color: kTextGrey),
                              ),
                            ],
                          ),
                        ),
                        if (address['isDefault'] == true)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: kOrange,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Principal',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  )),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  // Implementar agregar dirección
                },
                icon: const Icon(Icons.add),
                label: const Text('Agregar Dirección'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: kOrange),
                  foregroundColor: kOrange,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: kTextDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: kTextGrey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: kTextGrey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: kBackground,
        body: Center(
          child: CircularProgressIndicator(color: kOrange),
        ),
      );
    }

    return Scaffold(
      backgroundColor: kBackground,
      body: CustomScrollView(
        slivers: [
          // Custom Header with Avatar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: kOrange,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      kOrange,
                      kOrange.withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      // Avatar
                      Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.white,
                                width: 4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: avatarUrl != null && avatarUrl!.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: avatarUrl!,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) =>
                                          const Center(
                                        child: CircularProgressIndicator(
                                          color: kOrange,
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          const Center(
                                        child: Text(
                                          'U',
                                          style: TextStyle(
                                            color: kOrange,
                                            fontSize: 40,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        nombre.isNotEmpty
                                            ? nombre[0].toUpperCase()
                                            : 'U',
                                        style: const TextStyle(
                                          color: kOrange,
                                          fontSize: 40,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          if (_isUploadingImage)
                            Positioned.fill(
                              child: Container(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black38,
                                ),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _pickAndUploadImage,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: kOrange,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        nombre,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Balance Section
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kWhite,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Balance',
                    style: TextStyle(
                      color: kTextGrey,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${widget.balance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: kTextDark,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showRechargeBottomSheet,
                        icon: const Icon(Icons.add),
                        label: const Text('Recargar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kOrange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: kGold.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.star, color: kGold),
                              const SizedBox(height: 4),
                              Text(
                                '${widget.userPoints}',
                                style: const TextStyle(
                                  color: kTextDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                'Puntos',
                                style: TextStyle(
                                  color: kTextGrey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: kGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.shopping_bag, color: kGreen),
                              const SizedBox(height: 4),
                              Text(
                                '$_totalOrders',
                                style: const TextStyle(
                                  color: kTextDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                'Pedidos',
                                style: TextStyle(
                                  color: kTextGrey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Quick Actions
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Acciones Rápidas',
                    style: TextStyle(
                      color: kTextDark,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildQuickActionTile(
                    icon: Icons.location_on_outlined,
                    title: 'Direcciones',
                    subtitle: _savedAddresses.isNotEmpty
                        ? '${_savedAddresses.length} guardadas'
                        : 'Agregar dirección',
                    color: kTeal,
                    onTap: _showAddressesBottomSheet,
                  ),
                  const SizedBox(height: 12),
                  _buildQuickActionTile(
                    icon: Icons.history,
                    title: 'Historial de Pedidos',
                    subtitle: '$_totalOrders pedidos realizados',
                    color: kOrange,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Historial de pedidos en desarrollo'),
                          backgroundColor: kOrange,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildQuickActionTile(
                    icon: Icons.card_giftcard,
                    title: 'Mis Recompensas',
                    subtitle: '${widget.userPoints} puntos disponibles',
                    color: kGold,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Recompensas en desarrollo'),
                          backgroundColor: kOrange,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildQuickActionTile(
                    icon: Icons.support_agent,
                    title: 'Soporte',
                    subtitle: 'Ayuda y preguntas frecuentes',
                    color: kGreen,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Soporte técnico en desarrollo'),
                          backgroundColor: kOrange,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Sign Out Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        // Show confirmation dialog
                        final shouldLogout = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Cerrar Sesión'),
                            content: const Text(
                                '¿Estás seguro de que quieres cerrar sesión?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text(
                                  'Cancelar',
                                  style: TextStyle(color: kTextGrey),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kRed,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Cerrar Sesión'),
                              ),
                            ],
                          ),
                        );

                        if (shouldLogout != true) return;

                        try {
                          // Store context before async operations
                          final currentContext = context;

                          // Show loading
                          showDialog(
                            context: currentContext,
                            barrierDismissible: false,
                            builder: (dialogContext) => const Center(
                              child: CircularProgressIndicator(color: kOrange),
                            ),
                          );

                          await supabase.auth.signOut();

                          // Close loading dialog
                          if (currentContext.mounted) {
                            Navigator.pop(currentContext);
                          }

                          // Call the logout callback
                          widget.onSignOut();
                        } catch (e) {
                          // Close loading dialog if open
                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                          _showErrorSnackBar('Error al cerrar sesión: $e');
                        }
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Cerrar Sesión'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: kRed),
                        foregroundColor: kRed,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
