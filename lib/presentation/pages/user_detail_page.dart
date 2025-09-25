import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../core/theme/app_theme.dart';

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
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Perfil de Usuario',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppTheme.textSecondary),
            onPressed: () => _showEditDialog(),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppTheme.textSecondary),
            onSelected: (value) => _handleMenuAction(value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'chat',
                child: ListTile(
                  leading: Icon(Icons.chat, color: AppTheme.primaryColor),
                  title: Text('Iniciar chat'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'status',
                child: ListTile(
                  leading: Icon(Icons.person_outline, color: AppTheme.successColor),
                  title: Text('Cambiar estado'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'role',
                child: ListTile(
                  leading: Icon(Icons.admin_panel_settings, color: AppTheme.warningColor),
                  title: Text('Cambiar rol'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete, color: AppTheme.errorColor),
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
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowColorLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Foto de perfil
          Stack(
            children: [
              CircleAvatar(
                radius: 70,
                backgroundColor: AppTheme.backgroundColor,
                backgroundImage: widget.user.photoUrl != null 
                    ? NetworkImage(widget.user.photoUrl!)
                    : null,
                child: widget.user.photoUrl == null
                    ? Text(
                        widget.user.name.isNotEmpty ? widget.user.name[0].toUpperCase() : '?',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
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
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            widget.user.email,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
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
                    color: AppTheme.successColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Verificado',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.successColor,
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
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
        color = AppTheme.warningColor;
        text = 'Administrador';
        break;
      case 'moderator':
        color = AppTheme.primaryColor;
        text = 'Moderador';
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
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
        title: Text(
          'Cambiar Estado',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(
          'Selecciona el nuevo estado del usuario',
          style: Theme.of(context).textTheme.bodyMedium,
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
        title: Text(
          'Cambiar Rol',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(
          'Selecciona el nuevo rol del usuario',
          style: Theme.of(context).textTheme.bodyMedium,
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
        title: Text(
          'Eliminar Usuario',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(
          '¿Estás seguro de que quieres eliminar a ${widget.user.displayName}? Esta acción no se puede deshacer.',
          style: Theme.of(context).textTheme.bodyMedium,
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
