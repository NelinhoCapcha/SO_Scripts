#!/bin/sh
# Crea un acceso directo KDE en el escritorio para Menu_IP_FreeBSD.sh.
# Ejecutar este instalador desde la carpeta Descargas donde estan ambos archivos.

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
MENU="$SCRIPT_DIR/Menu_IP_FreeBSD.sh"

if [ ! -f "$MENU" ]; then
    echo "No se encontro: $MENU"
    echo "Deja Menu_IP_FreeBSD.sh junto a este instalador."
    exit 1
fi

chmod +x "$MENU"

# Detectar carpeta Escritorio configurada o usar una carpeta existente.
DESKTOP=""
if command -v xdg-user-dir >/dev/null 2>&1; then
    DESKTOP=$(xdg-user-dir DESKTOP 2>/dev/null || true)
fi
if [ -z "$DESKTOP" ] || [ ! -d "$DESKTOP" ]; then
    if [ -d "$HOME/Desktop" ]; then
        DESKTOP="$HOME/Desktop"
    elif [ -d "$HOME/Escritorio" ]; then
        DESKTOP="$HOME/Escritorio"
    else
        DESKTOP="$HOME/Desktop"
        mkdir -p "$DESKTOP"
    fi
fi

# Elegir terminal disponible. xterm es el fallback compatible con esta VM.
if command -v konsole >/dev/null 2>&1; then
    TERM_CMD=$(command -v konsole)
    TERM_ARGS='--noclose -e'
elif command -v xterm >/dev/null 2>&1; then
    TERM_CMD=$(command -v xterm)
    TERM_ARGS='-e'
else
    echo "No se encontro Konsole ni xterm."
    echo "Instala xterm con: su -c 'pkg install xterm'"
    exit 1
fi

# Escapar comillas y barras para la linea Exec del archivo .desktop.
escape_desktop() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

TERM_ESC=$(escape_desktop "$TERM_CMD")
MENU_ESC=$(escape_desktop "$MENU")
DESKTOP_FILE="$DESKTOP/Menu_IP_FreeBSD.desktop"

cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=Menu IP - FreeBSD
Comment=Configurar IPv4, consultar red y restaurar DHCP
Exec="$TERM_ESC" $TERM_ARGS /bin/sh "$MENU_ESC"
Icon=network-wired
Terminal=false
Categories=System;Network;
EOF

chmod +x "$DESKTOP_FILE"

echo
echo "Acceso directo creado:"
echo "$DESKTOP_FILE"
echo
echo "Terminal seleccionada: $TERM_CMD"
echo "Menu: $MENU"
echo
echo "Si KDE pregunta, selecciona 'Marcar como ejecutable' o 'Ejecutar'."
