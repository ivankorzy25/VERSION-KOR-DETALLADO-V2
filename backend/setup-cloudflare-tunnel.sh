#!/bin/bash

# Cloudflare Tunnel - Setup HTTPS en 2 minutos
# NO requiere: DNS, certificados, port forwarding, NADA

set -e

echo "🚀 Instalando Cloudflare Tunnel..."
echo ""

# 1. Descargar e instalar cloudflared
if ! command -v cloudflared &> /dev/null; then
    echo "📥 Descargando cloudflared..."
    wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
    sudo dpkg -i cloudflared-linux-amd64.deb
    rm cloudflared-linux-amd64.deb
    echo "✅ Cloudflared instalado"
else
    echo "✅ Cloudflared ya instalado"
fi

echo ""
echo "════════════════════════════════════════════════════════"
echo "✅ INSTALACIÓN COMPLETA"
echo "════════════════════════════════════════════════════════"
echo ""
echo "🚀 AHORA EJECUTA ESTO PARA INICIAR EL TÚNEL:"
echo ""
echo "   cloudflared tunnel --url http://localhost:3001"
echo ""
echo "📝 Te dará una URL como:"
echo "   https://xxxxx-xxxxx-xxxxx.trycloudflare.com"
echo ""
echo "💡 ESA URL ya tiene HTTPS automático y funciona desde cualquier lugar"
echo ""
echo "⚠️  IMPORTANTE: La URL cambia cada vez que reinicias el túnel"
echo "   Para URL permanente, necesitas crear una cuenta Cloudflare (gratis)"
echo ""
echo "════════════════════════════════════════════════════════"
