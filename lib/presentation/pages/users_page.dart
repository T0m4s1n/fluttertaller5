import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../services/database_setup_service.dart';
import '../../core/widgets/glass_effects.dart';
import '../../core/theme/app_theme.dart';
import 'user_detail_page.dart';
import 'chat_page.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final UserService _userService = UserService();
  final DatabaseSetupService _dbSetupService = DatabaseSetupService();
  final TextEditingController _searchController = TextEditingController();
  
  List<UserModel> _users = [];
  List<UserModel> _filteredUsers = [];
  bool _isLoading = false;
  String? _error;
  String _selectedFilter = 'all';
  String _selectedRole = 'all';
  bool _isVerifyingDatabase = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Primero verificar si la base de datos está configurada
      setState(() {
        _isVerifyingDatabase = true;
      });

      final isDatabaseReady = await _dbSetupService.verifyDatabaseSetup();
      
      if (!isDatabaseReady) {
        setState(() {
          _error = 'La base de datos no está configurada correctamente. Por favor, ejecuta el script SQL en Supabase.';
          _isLoading = false;
          _isVerifyingDatabase = false;
        });
        return;
      }

      setState(() {
        _isVerifyingDatabase = false;
      });


      // Cargar usuarios
      final users = await _userService.getUsers();
      setState(() {
        _users = users;
        _filteredUsers = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar usuarios: $e';
        _isLoading = false;
        _isVerifyingDatabase = false;
      });
    }
  }

  void _filterUsers() {
    final searchTerm = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredUsers = _users.where((user) {
        final matchesSearch = searchTerm.isEmpty ||
            user.name.toLowerCase().contains(searchTerm) ||
            user.email.toLowerCase().contains(searchTerm) ||
            (user.lastName?.toLowerCase().contains(searchTerm) ?? false);
        
        final matchesStatus = _selectedFilter == 'all' || user.status == _selectedFilter;
        final matchesRole = _selectedRole == 'all' || user.role == _selectedRole;
        
        return matchesSearch && matchesStatus && matchesRole;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: GlassAppBar(
        title: const Text('Usuarios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.textSecondary),
            onPressed: _loadUsers,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list, color: AppTheme.textSecondary),
            onSelected: (value) {
              setState(() {
                if (value.startsWith('status:')) {
                  _selectedFilter = value.split(':')[1];
                } else if (value.startsWith('role:')) {
                  _selectedRole = value.split(':')[1];
                }
                _filterUsers();
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'status:all',
                child: Text('Todos los estados'),
              ),
              const PopupMenuItem(
                value: 'status:active',
                child: Text('Activos'),
              ),
              const PopupMenuItem(
                value: 'status:inactive',
                child: Text('Inactivos'),
              ),
              const PopupMenuItem(
                value: 'status:suspended',
                child: Text('Suspendidos'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'role:all',
                child: Text('Todos los roles'),
              ),
              const PopupMenuItem(
                value: 'role:admin',
                child: Text('Administradores'),
              ),
              const PopupMenuItem(
                value: 'role:moderator',
                child: Text('Moderadores'),
              ),
              const PopupMenuItem(
                value: 'role:user',
                child: Text('Usuarios'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda y filtros
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.surfaceColor,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar usuarios...',
                      hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textTertiary,
                      ),
                    prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppTheme.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppTheme.borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                    ),
                    filled: true,
                    fillColor: AppTheme.backgroundColor,
                  ),
                    style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                // Chips de filtro activo
                if (_selectedFilter != 'all' || _selectedRole != 'all')
                  Row(
                    children: [
                      if (_selectedFilter != 'all')
                        Chip(
                          label: Text(
                            _selectedFilter == 'active' ? 'Activos' : 
                              _selectedFilter == 'inactive' ? 'Inactivos' : 'Suspendidos',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                              ),
                          ),
                          backgroundColor: AppTheme.primaryColor,
                          deleteIcon: const Icon(Icons.close, size: 16, color: Colors.white),
                          onDeleted: () {
                            setState(() {
                              _selectedFilter = 'all';
                              _filterUsers();
                            });
                          },
                        ),
                      const SizedBox(width: 8),
                      if (_selectedRole != 'all')
                        Chip(
                          label: Text(
                            _selectedRole == 'admin' ? 'Administradores' : 
                              _selectedRole == 'moderator' ? 'Moderadores' : 'Usuarios',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                              ),
                          ),
                          backgroundColor: AppTheme.successColor,
                          deleteIcon: const Icon(Icons.close, size: 16, color: Colors.white),
                          onDeleted: () {
                            setState(() {
                              _selectedRole = 'all';
                              _filterUsers();
                            });
                          },
                        ),
                    ],
                  ),
              ],
            ),
          ),
          // Lista de usuarios
          Expanded(
            child: _buildUsersList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateUserDialog(),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
            'Nuevo Usuario',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
        ),
      ),
    );
  }

  Widget _buildUsersList() {
    if (_isVerifyingDatabase) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
            const SizedBox(height: 16),
            Text(
              'Verificando configuración de la base de datos...',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (_isLoading && _users.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF007AFF)),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Color(0xFFFF3B30),
              ),
              const SizedBox(height: 16),
              Text(
                'Error al cargar usuarios',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (_error!.contains('base de datos no está configurada'))
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '📋 Pasos para configurar la base de datos:',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '1. Ve a tu Dashboard de Supabase\n'
                          '2. Selecciona tu proyecto\n'
                          '3. Ve a "SQL Editor"\n'
                          '4. Ejecuta el script SQL del archivo database_schema.sql\n'
                          '5. Verifica que las tablas se crearon en "Table Editor"',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            // Copiar el contenido del SQL al portapapeles
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Consulta el archivo database_schema.sql en tu proyecto'),
                                backgroundColor: Color(0xFF007AFF),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF007AFF),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Ver Script SQL'),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadUsers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007AFF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Reintentar',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.people_outline,
              size: 64,
              color: Color(0xFF999999),
            ),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isNotEmpty ? 'No se encontraron usuarios' : 'No hay usuarios',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isNotEmpty 
                  ? 'Intenta con otros términos de búsqueda'
                    : 'Agrega tu primer usuario para comenzar',
                style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUsers,
      color: const Color(0xFF007AFF),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredUsers.length,
        itemBuilder: (context, index) {
          final user = _filteredUsers[index];
          return UserCard(
            user: user,
            onTap: () => _navigateToUserDetail(user),
            onChat: () => _navigateToChat(user),
          );
        },
      ),
    );
  }

  void _navigateToUserDetail(UserModel user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserDetailPage(user: user),
      ),
    ).then((_) => _loadUsers());
  }

  void _navigateToChat(UserModel user) {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatPage(
          currentUserId: currentUser.id,
          otherUser: user,
        ),
      ),
    );
  }

  void _showCreateUserDialog() {
    // Implementar diálogo de creación de usuario
    showDialog(
      context: context,
      builder: (context) => const CreateUserDialog(),
    ).then((_) => _loadUsers());
  }
}

class UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;
  final VoidCallback onChat;

  const UserCard({
    super.key,
    required this.user,
    required this.onTap,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowColorLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppTheme.backgroundColor,
                  backgroundImage: user.photoUrl != null 
                      ? NetworkImage(user.photoUrl!)
                      : null,
                  child: user.photoUrl == null
                      ? Text(
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                // Información del usuario
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              user.displayName,
                                style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          _buildStatusChip(context),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      if (user.phone != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          user.phone!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildRoleChip(context),
                          const SizedBox(width: 8),
                          if (user.isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.successColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Verificado',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppTheme.successColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Botón de chat
                IconButton(
                  onPressed: onChat,
                  icon: const Icon(
                    Icons.chat_bubble_outline,
                    color: AppTheme.primaryColor,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color color;
    String text;
    
    switch (user.status) {
      case 'active':
        color = AppTheme.successColor;
        text = 'Activo';
        break;
      case 'inactive':
        color = AppTheme.textSecondary;
        text = 'Inactivo';
        break;
      case 'suspended':
        color = AppTheme.errorColor;
        text = 'Suspendido';
        break;
      default:
        color = AppTheme.textSecondary;
        text = 'Desconocido';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildRoleChip(BuildContext context) {
    Color color;
    String text;
    
    switch (user.role) {
      case 'admin':
        color = AppTheme.warningColor;
        text = 'Admin';
        break;
      case 'moderator':
        color = AppTheme.primaryColor;
        text = 'Mod';
        break;
      case 'user':
        color = AppTheme.textSecondary;
        text = 'Usuario';
        break;
      default:
        color = AppTheme.textSecondary;
        text = 'Usuario';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class CreateUserDialog extends StatefulWidget {
  const CreateUserDialog({super.key});

  @override
  State<CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends State<CreateUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nuevo Usuario',
                  style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ingresa el nombre',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                  ),
                  filled: true,
                  fillColor: AppTheme.backgroundColor,
                   labelStyle: Theme.of(context).textTheme.bodyMedium,
                   hintStyle: Theme.of(context).textTheme.bodyMedium,
                ),
                 style: Theme.of(context).textTheme.bodyLarge,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'usuario@ejemplo.com',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                  ),
                  filled: true,
                  fillColor: AppTheme.backgroundColor,
                   labelStyle: Theme.of(context).textTheme.bodyMedium,
                   hintStyle: Theme.of(context).textTheme.bodyMedium,
                ),
                 style: Theme.of(context).textTheme.bodyLarge,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El email es requerido';
                  }
                  if (!value.contains('@')) {
                    return 'Ingresa un email válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Teléfono (opcional)',
                  hintText: '+1 234 567 8900',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                  ),
                  filled: true,
                  fillColor: AppTheme.backgroundColor,
                   labelStyle: Theme.of(context).textTheme.bodyMedium,
                   hintStyle: Theme.of(context).textTheme.bodyMedium,
                ),
                 style: Theme.of(context).textTheme.bodyLarge,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.backgroundColor,
                        foregroundColor: AppTheme.textSecondary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancelar',
                          style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _createUser,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        shadowColor: AppTheme.primaryColor.withValues(alpha: 0.3),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Crear',
                          style: Theme.of(context).textTheme.titleMedium,
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final userService = UserService();
      await userService.createUser(
        email: _emailController.text.trim(),
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Usuario creado exitosamente'),
            backgroundColor: Color(0xFF34C759),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear usuario: $e'),
            backgroundColor: const Color(0xFFFF3B30),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
