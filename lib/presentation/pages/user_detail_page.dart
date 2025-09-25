import 'package:flutter/material.dart';
import '../../models/user_model.dart';

class UserDetailPage extends StatefulWidget {
  final UserModel user;

  const UserDetailPage({
    super.key,
    required this.user,
  });

  @override
  State<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends State<UserDetailPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text(
          'Perfil de Usuario',
          style: TextStyle(
            fontFamily: 'Geist',
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Color(0xFF666666)),
            onPressed: () => _showEditDialog(),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF666666)),
            onSelected: (value) => _handleMenuAction(value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'chat',
                child: ListTile(
                  leading: Icon(Icons.chat, color: Color(0xFF007AFF)),
                  title: Text('Iniciar chat'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'status',
                child: ListTile(
                  leading: Icon(Icons.person_outline, color: Color(0xFF34C759)),
                  title: Text('Cambiar estado'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'role',
                child: ListTile(
                  leading: Icon(Icons.admin_panel_settings, color: Color(0xFFFF9500)),
                  title: Text('Cambiar rol'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete, color: Color(0xFFFF3B30)),
                  title: Text('Eliminar usuario'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header con foto y info básica
            _buildHeader(),
            // Información detallada
            _buildUserInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Foto de perfil
          Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: const Color(0xFFF0F0F0),
                backgroundImage: widget.user.photoUrl != null 
                    ? NetworkImage(widget.user.photoUrl!)
                    : null,
                child: widget.user.photoUrl == null
                    ? Text(
                        widget.user.name.isNotEmpty ? widget.user.name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontFamily: 'Geist',
                          fontWeight: FontWeight.w600,
                          fontSize: 32,
                          color: Color(0xFF666666),
                        ),
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.circle,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Nombre y email
          Text(
            widget.user.displayName,
            style: const TextStyle(
              fontFamily: 'Geist',
              fontWeight: FontWeight.w600,
              fontSize: 24,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.user.email,
            style: const TextStyle(
              fontFamily: 'Geist',
              fontSize: 16,
              color: Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 16),
          // Chips de estado y rol
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatusChip(),
              const SizedBox(width: 12),
              _buildRoleChip(),
              if (widget.user.isVerified) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF34C759).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Verificado',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF34C759),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Información personal
          _buildInfoSection(
            title: 'Información Personal',
            icon: Icons.person_outline,
            children: [
              if (widget.user.phone != null)
                _buildInfoItem('Teléfono', widget.user.phone!),
              if (widget.user.birthDate != null)
                _buildInfoItem('Fecha de nacimiento', 
                    '${widget.user.birthDate!.day}/${widget.user.birthDate!.month}/${widget.user.birthDate!.year}'),
              if (widget.user.gender != null)
                _buildInfoItem('Género', _getGenderText(widget.user.gender!)),
              if (widget.user.bio != null && widget.user.bio!.isNotEmpty)
                _buildInfoItem('Biografía', widget.user.bio!),
            ],
          ),
          const SizedBox(height: 16),
          // Información de cuenta
          _buildInfoSection(
            title: 'Información de Cuenta',
            icon: Icons.account_circle_outlined,
            children: [
              _buildInfoItem('ID de usuario', widget.user.id ?? 'N/A'),
              _buildInfoItem('Fecha de registro', 
                  '${widget.user.createdAt.day}/${widget.user.createdAt.month}/${widget.user.createdAt.year}'),
              if (widget.user.lastLogin != null)
                _buildInfoItem('Último acceso', 
                    '${widget.user.lastLogin!.day}/${widget.user.lastLogin!.month}/${widget.user.lastLogin!.year}'),
              _buildInfoItem('Email verificado', widget.user.emailVerified ? 'Sí' : 'No'),
              _buildInfoItem('Teléfono verificado', widget.user.phoneVerified ? 'Sí' : 'No'),
            ],
          ),
          const SizedBox(height: 16),
          // Estadísticas
          _buildInfoSection(
            title: 'Estadísticas',
            icon: Icons.analytics_outlined,
            children: [
              _buildInfoItem('Estado de cuenta', _getStatusText(widget.user.status)),
              _buildInfoItem('Rol', _getRoleText(widget.user.role)),
              _buildInfoItem('Última actualización', 
                  '${widget.user.updatedAt.day}/${widget.user.updatedAt.month}/${widget.user.updatedAt.year}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF007AFF), size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Geist',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF333333),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Geist',
                fontSize: 14,
                color: Color(0xFF666666),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Geist',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip() {
    Color color;
    String text;
    
    switch (widget.user.status) {
      case 'active':
        color = const Color(0xFF34C759);
        text = 'Activo';
        break;
      case 'inactive':
        color = const Color(0xFF8E8E93);
        text = 'Inactivo';
        break;
      case 'suspended':
        color = const Color(0xFFFF3B30);
        text = 'Suspendido';
        break;
      default:
        color = const Color(0xFF8E8E93);
        text = 'Desconocido';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Geist',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildRoleChip() {
    Color color;
    String text;
    
    switch (widget.user.role) {
      case 'admin':
        color = const Color(0xFFFF9500);
        text = 'Administrador';
        break;
      case 'moderator':
        color = const Color(0xFF5856D6);
        text = 'Moderador';
        break;
      case 'user':
        color = const Color(0xFF666666);
        text = 'Usuario';
        break;
      default:
        color = const Color(0xFF666666);
        text = 'Usuario';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Geist',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (widget.user.status) {
      case 'active':
        return const Color(0xFF34C759);
      case 'inactive':
        return const Color(0xFF8E8E93);
      case 'suspended':
        return const Color(0xFFFF3B30);
      default:
        return const Color(0xFF8E8E93);
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'active':
        return 'Activo';
      case 'inactive':
        return 'Inactivo';
      case 'suspended':
        return 'Suspendido';
      default:
        return 'Desconocido';
    }
  }

  String _getRoleText(String role) {
    switch (role) {
      case 'admin':
        return 'Administrador';
      case 'moderator':
        return 'Moderador';
      case 'user':
        return 'Usuario';
      default:
        return 'Usuario';
    }
  }

  String _getGenderText(String gender) {
    switch (gender) {
      case 'male':
        return 'Masculino';
      case 'female':
        return 'Femenino';
      case 'other':
        return 'Otro';
      case 'prefer_not_to_say':
        return 'Prefiero no decir';
      default:
        return 'No especificado';
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'chat':
        // Navegar al chat
        Navigator.pop(context);
        break;
      case 'status':
        _showStatusDialog();
        break;
      case 'role':
        _showRoleDialog();
        break;
      case 'delete':
        _showDeleteDialog();
        break;
    }
  }

  void _showEditDialog() {
    // Implementar edición de usuario
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text('Editar Usuario'),
        content: Text('Funcionalidad de edición en desarrollo'),
        actions: [
          TextButton(
            onPressed: null,
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showStatusDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Cambiar Estado',
          style: TextStyle(fontFamily: 'Geist'),
        ),
        content: const Text(
          'Selecciona el nuevo estado del usuario',
          style: TextStyle(fontFamily: 'Geist'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implementar cambio de estado
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _showRoleDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Cambiar Rol',
          style: TextStyle(fontFamily: 'Geist'),
        ),
        content: const Text(
          'Selecciona el nuevo rol del usuario',
          style: TextStyle(fontFamily: 'Geist'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implementar cambio de rol
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Eliminar Usuario',
          style: TextStyle(fontFamily: 'Geist'),
        ),
        content: Text(
          '¿Estás seguro de que quieres eliminar a ${widget.user.displayName}? Esta acción no se puede deshacer.',
          style: const TextStyle(fontFamily: 'Geist'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implementar eliminación
            },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFFF3B30),
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
