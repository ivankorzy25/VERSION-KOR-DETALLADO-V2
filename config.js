// ============================================
// CONFIGURACIÓN DEL SISTEMA
// ============================================

// Detectar modo basado en el hostname
const CONFIG = {
    // Modo admin: cuando estás en tu servidor local
    isAdminMode: window.location.hostname === 'lista-precios.duckdns.org' ||
                 window.location.hostname === '190.50.173.83' ||
                 window.location.hostname === 'localhost',

    // URLs del sistema
    adminURL: 'https://lista-precios.duckdns.org',
    publicURL: 'https://lista-precios.generadores.ar',

    // API endpoint (solo disponible en servidor local)
    apiBaseURL: window.location.hostname === 'lista-precios.duckdns.org' ||
                window.location.hostname === '190.50.173.83' ||
                window.location.hostname === 'localhost'
                ? 'https://lista-precios.duckdns.org/api'
                : null
};

// Si estamos en modo público y no hay API, deshabilitar funciones de edición
if (!CONFIG.isAdminMode) {
    console.log('🌐 Modo Público - Solo lectura');
    console.log('📝 Para editar, visita:', CONFIG.adminURL);
} else {
    console.log('🔧 Modo Administración - Edición habilitada');
}
