# 🚨 SOLUCIÓN ERROR 403 UNAUTHORIZED - SUPABASE STORAGE

## 🔍 **Análisis del problema:**
El error `403 Unauthorized` ocurre cuando un usuario autenticado intenta subir archivos a Supabase Storage sin los permisos adecuados.

## 🛠️ **Pasos para solucionar:**

### **1. Ejecutar el SQL para corregir RLS Policies:**
```sql
-- Copiar y ejecutar este SQL en Supabase Dashboard > SQL Editor
-- Archivo: fix_storage_rls.sql

-- Fix RLS policies for storage access
-- Allow authenticated users to upload to avatars bucket
-- Allow users to read their own avatars

-- Drop existing policies
DROP POLICY IF EXISTS "authenticated_users_can_upload_avatars";

-- Create policy for avatar uploads
CREATE POLICY "authenticated_users_can_upload_avatars" ON storage
FOR INSERT WITH CHECK (
  bucket_id = 'avatars' AND
  auth.role() = 'authenticated'
)
TO public
WITH CHECK (auth.uid()::text = (storage.foldername || '/' || auth.uid()::text) || '/' || name)
ALLOW ALL;

-- Create policy for avatar reads
CREATE POLICY "authenticated_users_can_read_avatars" ON storage
FOR SELECT
USING (
  bucket_id = 'avatars' AND
  auth.role() = 'authenticated'
)
WITH CHECK (auth.uid()::text = (storage.foldername || '/' || auth.uid()::text) || '/' || name)
ALLOW ALL;
```

### **2. Configurar bucket público:**
1. Ir a **Supabase Dashboard**
2. Navegar a **Storage**
3. Seleccionar bucket **"avatars"**
4. En **Settings**, configurar:
   - **Public**: Habilitar acceso público
   - **Allowed MIME types**: `image/jpeg`, `image/png`, `image/webp`

### **3. Verificar políticas existentes:**
```sql
-- Revisar políticas actuales
SELECT * FROM pg_policies 
WHERE tablename = 'storage';
```

## 🔧 **Alternativa rápida - Configuración manual:**

### **Opción A: Deshabilitar RLS temporalmente:**
```sql
-- Temporal deshabilitar RLS para testing
ALTER TABLE storage DISABLE ROW LEVEL SECURITY;
```

### **Opción B: Política más permisiva:**
```sql
-- Política más permisiva para desarrollo
CREATE POLICY "allow_all_authenticated" ON storage
FOR ALL
USING (
  bucket_id = 'avatars' AND
  auth.role() = 'authenticated'
)
TO public
ALLOW ALL;
```

## ⚡ **Solución inmediata (Recomendada):**

### **Ejecutar el SQL fix_storage_rls.sql:**
1. Copiar el contenido del archivo `fix_storage_rls.sql`
2. Ir a **Supabase Dashboard > SQL Editor**
3. Pegar y ejecutar el SQL
4. Verificar que las políticas se creen correctamente

### **Configurar bucket público:**
1. **Supabase Dashboard > Storage > avatars**
2. **Settings > Public**: ✅ Habilitar
3. **Allowed MIME types**: `image/jpeg`, `image/png`

## 🧪 **Test después de aplicar:**
1. **Cerrar sesión** y volver a iniciar
2. **Intentar subir foto de perfil** nuevamente
3. **Verificar que funcione** sin error 403

## 📋 **Resumen:**
- ✅ **Archivo SQL creado**: `fix_storage_rls.sql`
- ✅ **Instrucciones detalladas**
- ✅ **Múltiples soluciones** propuestas
- ⚠️ **Ejecutar SQL** en Supabase Dashboard

**El error 403 se resolverá ejecutando las políticas RLS correctas.**
