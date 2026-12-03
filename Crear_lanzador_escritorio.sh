#!/bin/sh
# Crea un lanzador en el Escritorio del usuario actual.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$SCRIPT_DIR/Menu_IP_FreeBSD.sh"
DESKTOP_DIR="$HOME/Desktop"
mkdir -p "$DESKTOP_DIR"
cat > "$DESKTOP_DIR/Menu_IP_FreeBSD.desktop" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Menu IP - FreeBSD
Comment=Configurar IPv4 para el laboratorio
Exec=konsole -e su - root -c "sh '$TARGET'"
Icon=network-wired
Terminal=false
Categories=System;Network;
EOF
chmod +x "$DESKTOP_DIR/Menu_IP_FreeBSD.desktop"
echo "Lanzador creado en: $DESKTOP_DIR/Menu_IP_FreeBSD.desktop"
echo "Si KDE pregunta, selecciona 'Marcar como ejecutable' o 'Permitir ejecutar'."
