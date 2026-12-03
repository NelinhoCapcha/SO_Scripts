#!/bin/sh
# Menu interactivo para configurar IPv4 en FreeBSD 15.x.
# Se ejecuta desde xterm/Konsole y solicita privilegios root cuando hace falta.

set -u

SCRIPT_PATH=$(realpath "$0" 2>/dev/null || echo "$0")

if [ "$(id -u)" -ne 0 ]; then
    echo "Se necesitan permisos de administrador para modificar la red."
    echo "Se solicitara la contrasena de root."
    exec su -m root -c "/bin/sh '$SCRIPT_PATH'"
fi

IFACE="em0"

pause() {
    printf "\nPresiona ENTER para continuar..."
    read answer
}

valid_ipv4() {
    echo "$1" | awk -F. '
    NF != 4 { exit 1 }
    {
      for (i=1; i<=4; i++) {
        if ($i !~ /^[0-9]+$/ || $i < 0 || $i > 255) exit 1
      }
    }'
}

show_network() {
    echo
    echo "=== Direccion de red ($IFACE) ==="
    ifconfig "$IFACE"
    echo
    echo "=== Rutas IPv4 ==="
    netstat -rn -f inet
    echo
    echo "=== Configuracion persistente ==="
    grep -E '^(ifconfig_'"$IFACE"'=|defaultrouter=)' /etc/rc.conf 2>/dev/null || true
}

configure_static() {
    printf "Interfaz [%s]: " "$IFACE"
    read chosen_iface
    [ -n "$chosen_iface" ] && IFACE="$chosen_iface"

    if ! ifconfig "$IFACE" >/dev/null 2>&1; then
        echo "No existe la interfaz $IFACE. Revisa el nombre con: ifconfig"
        pause
        return
    fi

    printf "Direccion IPv4 (ej. 11.11.11.118): "
    read ip
    if ! valid_ipv4 "$ip"; then
        echo "Direccion IPv4 no valida."
        pause
        return
    fi

    printf "Mascara (ej. 255.255.255.0): "
    read mask
    if ! valid_ipv4 "$mask"; then
        echo "Mascara no valida."
        pause
        return
    fi

    printf "Puerta de enlace (ej. 11.11.11.254; ENTER para omitir): "
    read gateway
    if [ -n "$gateway" ] && ! valid_ipv4 "$gateway"; then
        echo "Puerta de enlace no valida."
        pause
        return
    fi

    echo
    echo "Aplicando IPv4 en $IFACE..."
    if ! ifconfig "$IFACE" inet "$ip" netmask "$mask"; then
        echo "No se pudo aplicar la direccion."
        pause
        return
    fi

    sysrc "ifconfig_${IFACE}=inet $ip netmask $mask" >/dev/null

    if [ -n "$gateway" ]; then
        sysrc "defaultrouter=$gateway" >/dev/null
        route -n delete default >/dev/null 2>&1 || true
        if ! route -n add default "$gateway"; then
            echo "La IP se aplico, pero no se pudo agregar la ruta."
            echo "Comprueba que el gateway exista y sea alcanzable en esta red."
        fi
    else
        sysrc -x defaultrouter >/dev/null 2>&1 || true
        route -n delete default >/dev/null 2>&1 || true
    fi

    echo
    echo "Configuracion aplicada y guardada en /etc/rc.conf."
    show_network
    pause
}

restore_dhcp() {
    printf "Interfaz [%s]: " "$IFACE"
    read chosen_iface
    [ -n "$chosen_iface" ] && IFACE="$chosen_iface"

    if ! ifconfig "$IFACE" >/dev/null 2>&1; then
        echo "No existe la interfaz $IFACE."
        pause
        return
    fi

    echo "Configurando $IFACE para obtener IPv4 por DHCP..."
    sysrc "ifconfig_${IFACE}=DHCP" >/dev/null
    sysrc -x defaultrouter >/dev/null 2>&1 || true
    ifconfig "$IFACE" up
    dhclient -r "$IFACE" >/dev/null 2>&1 || true
    dhclient "$IFACE"

    echo
    echo "Solicitud DHCP completada. Comprueba IP, ruta y DNS."
    show_network
    pause
}

while :; do
    clear
    echo "=========================================="
    echo "       MENU DE RED - FreeBSD 15"
    echo "=========================================="
    echo "Interfaz actual: $IFACE"
    echo
    echo "1) Configurar IPv4 manual"
    echo "2) Consultar IP y rutas actuales"
    echo "3) Restaurar DHCP (Internet por NAT)"
    echo "4) Salir"
    echo
    printf "Selecciona una opcion: "
    read option

    case "$option" in
        1) configure_static ;;
        2) show_network; pause ;;
        3) restore_dhcp ;;
        4) exit 0 ;;
        *) echo "Opcion no valida."; pause ;;
    esac
done
