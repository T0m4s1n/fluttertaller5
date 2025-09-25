# 🗄️ Configuración de la Base de Datos - Supabase

## ⚠️ **IMPORTANTE: Debes ejecutar este script SQL en tu proyecto de Supabase**

### 📋 **Pasos para configurar la base de datos:**

1. **Accede a tu Dashboard de Supabase:**
   - Ve a [https://supabase.com/dashboard](https://supabase.com/dashboard)
   - Inicia sesión con tu cuenta
   - Selecciona tu proyecto: `fksgqkjunbixekhiixix`

2. **Ejecuta el Script SQL:**
   - En el menú lateral, haz clic en **"SQL Editor"**
   - Crea una nueva consulta
   - Copia y pega **TODO** el contenido del archivo `database_schema.sql`
   - Haz clic en **"Run"** para ejecutar el SQL

3. **Verifica que las tablas se crearon:**
   - Ve a **"Table Editor"** en el menú lateral
   - Deberías ver las siguientes tablas:
     - ✅ `users` - Tabla principal de usuarios
     - ✅ `messages` - Tabla de mensajes para el chat
     - ✅ `user_profiles` - Perfiles extendidos de usuarios
     - ✅ `user_sessions` - Sesiones de usuario

4. **Configuración de Storage (Almacenamiento):**
   - Ve a **"Storage"** en el menú lateral
   - Deberías ver estos buckets creados:
     - ✅ `user-photos` - Para fotos de perfil
     - ✅ `message-attachments` - Para archivos adjuntos

### 🔧 **Qué hace este script:**

- **Crea las tablas necesarias** con la estructura correcta
- **Configura índices** para mejorar el rendimiento
- **Establece políticas de seguridad** (RLS - Row Level Security)
- **Crea funciones automáticas** para actualizar timestamps
- **Configura buckets de almacenamiento** para imágenes y archivos
- **Crea políticas de almacenamiento** para acceso seguro

### 🚨 **Si tienes errores:**

1. **Error "relation already exists":**
   - Algunas tablas ya existen, esto es normal
   - El script continuará creando las que faltan

2. **Error de permisos:**
   - Asegúrate de estar logueado como el propietario del proyecto
   - Verifica que tienes permisos de administrador

3. **Error de conexión:**
   - Verifica que tu proyecto de Supabase esté activo
   - Revisa que la URL y las credenciales sean correctas

### ✅ **Verificación:**

Después de ejecutar el script, tu app debería:
- ✅ Cargar usuarios correctamente
- ✅ Mostrar la lista de usuarios
- ✅ Permitir crear nuevos usuarios
- ✅ Funcionar el sistema de chat

### 📞 **Soporte:**

Si sigues teniendo problemas:
1. Revisa la consola de Supabase para errores
2. Verifica que las tablas tengan datos
3. Asegúrate de que las políticas RLS estén habilitadas
4. Contacta al desarrollador si necesitas ayuda adicional

---

**🎯 Una vez configurado, tu app estará lista para usar con todas las funcionalidades!**
