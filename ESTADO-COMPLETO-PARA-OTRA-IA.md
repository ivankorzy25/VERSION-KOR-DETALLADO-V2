# ESTADO COMPLETO DEL PROYECTO - PARA OTRA IA

## 📋 CONTEXTO DEL PROYECTO

**Proyecto:** Lista de precios de KOR Generadores
**Usuario:** Ivan (desarrollador argentino)
**Objetivo:** Sistema de gestión de productos con editor de imágenes que funcione desde cualquier lugar

---

## 🏗️ ARQUITECTURA ACTUAL

### Frontend
- **Ubicación:** GitHub Pages (https://ivankorzy25.github.io/VERSION-KOR-DETALLADO/)
- **Dominio custom:** https://lista-precios.generadores.ar
- **Tecnología:** HTML/CSS/JavaScript puro (sin frameworks)
- **Protocolo:** HTTPS (obligatorio por GitHub Pages)

### Backend
- **Servidor:** Ubuntu 24.04 LTS
- **IP Local:** 192.168.1.100
- **IP Pública:** 190.50.173.83
- **Tecnología:** Node.js + Express
- **Puerto interno:** 3001
- **Process Manager:** PM2 (proceso: "kor-backend")
- **Credenciales SSH:** ivan@192.168.1.100 / Alvlgeddl2025

### Infraestructura
- **Nginx:** Instalado en puerto 80/443 como reverse proxy
- **Firewall:** UFW con puertos 80/443 abiertos
- **Router:** Port forwarding configurado (80→192.168.1.100:80, 443→192.168.1.100:443)

---

## 🎯 QUÉ NECESITA FUNCIONAR

### Funcionalidad Principal: Editor de Imágenes

El usuario necesita un editor de imágenes que permita:

1. **Subir imágenes** desde el navegador al servidor Ubuntu
2. **Eliminar imágenes** del servidor
3. **Reordenar imágenes** (drag & drop)
4. Todo esto debe funcionar desde **GitHub Pages (HTTPS)** llamando al backend

### Modo de Uso

1. Usuario accede a: https://lista-precios.generadores.ar
2. Activa "Modo Interno" con código: `2323`
3. Login con: admin / kor2025
4. Abre cualquier producto (ej: Logus GL3300AM)
5. Hace clic en "Editar Imágenes"
6. Debe poder subir/eliminar/reordenar imágenes

---

## ❌ EL PROBLEMA PRINCIPAL

**GitHub Pages usa HTTPS obligatorio.**
**No puede llamar a HTTP (Mixed Content Security).**

Por eso necesitamos que el backend también tenga HTTPS válido.

---

## 🔧 INTENTOS REALIZADOS (TODOS FALLARON)

### Intento 1: DuckDNS + Let's Encrypt
- ✅ DNS configurado: lista-precios.duckdns.org → 190.50.173.83
- ✅ Token: 80c609d9-beed-49f2-8e97-d1b7e0b93617
- ❌ **Falló:** DNS no propagó globalmente (solo funciona localmente con ISP)
- ❌ Let's Encrypt no puede validar el dominio (error SERVFAIL en DNS)

**Scripts creados:**
- `backend/setup-https.sh` - Setup completo con IPv4 fix
- `backend/setup-https-with-sudo.sh` - Con contraseña sudo incluida
- `backend/CONFIGURAR-HTTPS.md` - Documentación completa

### Intento 2: Certificado Autofirmado
- ✅ Certificado creado exitosamente
- ✅ Nginx configurado con HTTPS
- ❌ **Falló:** Navegador requiere aceptar certificado manualmente
- ❌ Aunque se acepta, sigue dando error 401 Unauthorized

**Script creado:**
- `backend/setup-selfsigned.sh` - Genera certificado autofirmado

### Intento 3: Cloudflare Tunnel (ACTUAL)
- ✅ Cloudflared instalado
- ✅ Túnel funcionando en: https://phpbb-lists-parameter-sanyo.trycloudflare.com
- ✅ HTTPS automático válido
- ❌ **PROBLEMA ACTUAL:** Error CORS

**Error exacto en consola del navegador:**
```
Access to fetch at 'https://phpbb-lists-parameter-sanyo.trycloudflare.com/api/images/delete'
from origin 'https://lista-precios.generadores.ar' has been blocked by CORS policy:
Response to preflight request doesn't pass access control check:
No 'Access-Control-Allow-Origin' header is present on the requested resource.
```

**Estado del túnel:**
- Comando ejecutándose: `cloudflared tunnel --url http://localhost:80`
- URL actual: https://phpbb-lists-parameter-sanyo.trycloudflare.com
- Apunta a Nginx (puerto 80) que tiene CORS configurado
- **Pero CORS sigue fallando**

---

## 📁 ESTRUCTURA DE ARCHIVOS CLAVE

### Frontend (GitHub Pages)

**api.js** - Cliente API
```javascript
const API_CONFIG = {
    baseURL: 'https://phpbb-lists-parameter-sanyo.trycloudflare.com/api',
    timeout: 30000
};
```

**script.js** - Funciones del editor
- `deleteSelectedImages()` - Llama a `window.KorAPI.images.delete()`
- `addFilesFromExplorer()` - Llama a `window.KorAPI.images.upload()`
- `saveImageChanges()` - Llama a `window.KorAPI.images.reorder()`

### Backend (Ubuntu Server)

**Ubicación:** `/home/ivan/projects/VERSION-KOR-DETALLADO/backend`

**server.js** - Express server
```javascript
// Puerto: 3001
// Endpoints:
- POST /api/auth/login
- POST /api/images/upload
- DELETE /api/images/delete
- POST /api/images/reorder
- GET /api/health
```

**Nginx config:** `/etc/nginx/sites-available/kor-backend`
```nginx
server {
    listen 80;

    location /api {
        proxy_pass http://localhost:3001;

        # CORS headers
        add_header 'Access-Control-Allow-Origin' '*' always;
        add_header 'Access-Control-Allow-Methods' 'GET, POST, DELETE, OPTIONS' always;
        add_header 'Access-Control-Allow-Headers' 'Authorization, Content-Type' always;

        if ($request_method = 'OPTIONS') {
            return 204;
        }
    }
}
```

---

## 🔍 DIAGNÓSTICO ACTUAL

### Lo que SÍ funciona
1. ✅ Backend Node.js corriendo en puerto 3001
2. ✅ PM2 mantiene el proceso activo
3. ✅ Nginx instalado y configurado
4. ✅ Cloudflare Tunnel activo y accesible
5. ✅ HTTPS válido desde Cloudflare
6. ✅ Frontend carga correctamente en GitHub Pages

### Lo que NO funciona
1. ❌ CORS bloqueado desde Cloudflare Tunnel
2. ❌ Frontend no puede hacer peticiones DELETE al backend
3. ❌ Editor de imágenes no puede eliminar/subir/reordenar

### Error específico
```
DELETE https://phpbb-lists-parameter-sanyo.trycloudflare.com/api/images/delete net::ERR_FAILED
```

Y en consola:
```
No 'Access-Control-Allow-Origin' header is present on the requested resource
```

---

## 🤔 POSIBLE CAUSA DEL PROBLEMA

**Hipótesis:** Aunque Nginx tiene CORS configurado, Cloudflare Tunnel puede estar:
1. No pasando los headers CORS correctamente
2. Requiriendo configuración adicional para CORS
3. Bloqueando peticiones preflight (OPTIONS)

**Alternativas NO probadas:**
1. Configurar CORS directamente en el backend Node.js (además de Nginx)
2. Usar un túnel de Cloudflare con cuenta (no quick tunnel)
3. Usar otro servicio de túnel (ngrok, localtunnel, etc.)
4. Servir TODO desde el servidor local (olvidar GitHub Pages para uso interno)

---

## 📊 VERIFICACIÓN DE ESTADO

### Comandos útiles para diagnosticar

**En el servidor Ubuntu:**
```bash
# Ver backend logs
pm2 logs kor-backend

# Ver estado Nginx
sudo systemctl status nginx
sudo nginx -t

# Test local del backend
curl http://localhost:3001/api/health

# Test local de Nginx
curl http://localhost/api/health

# Ver túnel Cloudflare
# (debe estar corriendo en otra terminal)
```

**Desde Windows (navegador):**
```
# Test del túnel
https://phpbb-lists-parameter-sanyo.trycloudflare.com/api/health

# Ver consola del navegador (F12)
# Buscar errores CORS
```

---

## 🎯 LO QUE NECESITA LA OTRA IA HACER

### Objetivo claro:
**Hacer que el editor de imágenes funcione desde GitHub Pages (HTTPS) llamando al backend Ubuntu.**

### Opciones a explorar:

**Opción A: Arreglar CORS en Cloudflare Tunnel**
- Investigar cómo configurar CORS en Cloudflare Tunnel
- O agregar CORS en el backend Node.js directamente
- Verificar que los headers se pasen correctamente

**Opción B: Usar otro servicio de túnel**
- ngrok (tiene CORS mejor soportado?)
- localtunnel
- Cualquier alternativa que maneje CORS bien

**Opción C: Servir todo desde el servidor local**
- Olvidar GitHub Pages para el editor
- Hacer que Nginx sirva tanto el frontend como el backend
- Acceder desde: http://192.168.1.100 (solo red local)
- Esta es la opción MÁS SIMPLE pero funciona solo en red local

**Opción D: Configuración de Nginx más compleja**
- Hacer que Nginx sirva el frontend de GitHub Pages como proxy
- Configurar CORS correctamente en múltiples niveles

---

## 💾 ARCHIVOS IMPORTANTES CREADOS

```
backend/
├── server.js                      # Backend Node.js/Express
├── setup-https.sh                 # Setup Let's Encrypt (falló - DNS)
├── setup-https-with-sudo.sh      # Setup Let's Encrypt con sudo
├── setup-selfsigned.sh           # Certificado autofirmado
├── setup-cloudflare-tunnel.sh    # Instalar Cloudflare Tunnel
└── CONFIGURAR-HTTPS.md           # Guía completa HTTPS

HTTPS-STATUS.md                    # Estado detallado de HTTPS
ESTADO-COMPLETO-PARA-OTRA-IA.md   # Este archivo

api.js                             # Cliente API frontend
script.js                          # Lógica del editor de imágenes
```

---

## 🔑 CREDENCIALES Y DATOS IMPORTANTES

### Servidor Ubuntu
- SSH: `ivan@192.168.1.100`
- Password: `Alvlgeddl2025`
- Sudo: misma contraseña

### Backend API
- Usuario admin: `admin`
- Contraseña admin: `kor2025`
- Token JWT en localStorage: `kor_api_token`

### DuckDNS
- Dominio: `lista-precios.duckdns.org`
- Token: `80c609d9-beed-49f2-8e97-d1b7e0b93617`
- Script update: `~/duckdns/duck.sh`

### GitHub
- Repo: https://github.com/ivankorzy25/VERSION-KOR-DETALLADO
- Token en commits (ver git log)

### Cloudflare Tunnel (Actual)
- URL: https://phpbb-lists-parameter-sanyo.trycloudflare.com
- Comando: `cloudflared tunnel --url http://localhost:80`
- ⚠️ URL cambia cada vez que se reinicia

---

## 🚨 FRUSTRACIONES DEL USUARIO

El usuario Ivan está frustrado porque:
1. Llevamos HORAS intentando hacer funcionar HTTPS
2. Cada solución falla por una razón diferente
3. Problemas de DNS, certificados, CORS, etc.
4. Siente que debería ser más simple
5. Quiere algo que "simplemente funcione"

**Su expectativa:** Poder editar imágenes desde el navegador sin complicaciones técnicas.

---

## 🎬 PRÓXIMOS PASOS RECOMENDADOS

### Paso 1: Diagnosticar CORS más profundo
```bash
# Desde el servidor, hacer request con curl simulando navegador
curl -X OPTIONS \
  -H "Origin: https://lista-precios.generadores.ar" \
  -H "Access-Control-Request-Method: DELETE" \
  -H "Access-Control-Request-Headers: Authorization, Content-Type" \
  -v \
  https://phpbb-lists-parameter-sanyo.trycloudflare.com/api/images/delete
```

Ver qué headers retorna. Si no retorna `Access-Control-Allow-Origin`, ahí está el problema.

### Paso 2: Agregar CORS en Node.js directamente

Instalar cors en el backend:
```bash
cd /home/ivan/projects/VERSION-KOR-DETALLADO/backend
npm install cors
```

Modificar `server.js`:
```javascript
const cors = require('cors');
app.use(cors({
    origin: '*',
    methods: ['GET', 'POST', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Authorization', 'Content-Type']
}));
```

Reiniciar:
```bash
pm2 restart kor-backend
```

### Paso 3: Si sigue fallando, considerar opción local

Simplemente servir todo desde http://192.168.1.100 y olvidar HTTPS para uso interno.

---

## 📞 RESUMEN EJECUTIVO PARA LA OTRA IA

**Situación:**
- Frontend HTTPS en GitHub Pages
- Backend HTTP en servidor Ubuntu local
- Necesitan comunicarse

**Problema:**
- Mixed Content Security bloquea HTTP desde HTTPS
- Intentamos HTTPS con DuckDNS: falló DNS
- Intentamos certificado autofirmado: requiere aceptación manual
- Intentamos Cloudflare Tunnel: CORS bloqueado

**Estado actual:**
- Cloudflare Tunnel corriendo: https://phpbb-lists-parameter-sanyo.trycloudflare.com
- Backend funciona: http://localhost:3001
- Nginx con CORS: http://localhost:80
- Error: CORS bloqueado en peticiones DELETE desde frontend

**Lo que necesita:**
- Hacer funcionar las peticiones API desde GitHub Pages al backend
- Eliminar, subir y reordenar imágenes debe funcionar
- Solución simple y que no requiera rehacer todo cada vez que se reinicia el servidor

**Usuario frustrado:** Quiere algo que funcione YA, sin más complicaciones técnicas.

---

**Última actualización:** 10 Noviembre 2025, 19:54 UTC
**Cloudflare Tunnel activo:** SÍ (en terminal SSH abierta)
**Backend PM2:** Corriendo
**GitHub Pages:** Actualizado con última URL de Cloudflare
