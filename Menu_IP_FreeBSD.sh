#!/bin/sh
DEFAULT_IF="em0"
pause() { echo; printf "Presiona ENTER para volver al menu..."; read answer; }

if [ "$(id -u)" -ne 0 ]; then
  echo "Este menu necesita permisos de root."
  echo "Abre una terminal, ejecuta 'su -' y vuelve a iniciar el menu."
  pause
  exit 1
fi

while true; do
  clear
  echo "=========================================="
  echo "       MENU DE RED - FreeBSD 15"
  echo "=========================================="
  echo "Interfaz predeterminada: $DEFAULT_IF"
  echo "1) Configurar IPv4 manual"
  echo "2) Consultar IP y rutas actuales"
  echo "3) Salir"
  printf "Selecciona una opcion: "
  read opt
  case "$opt" in
    1)
      printf "Interfaz [em0]: "; read iface
      [ -n "$iface" ] || iface="$DEFAULT_IF"
      if ! ifconfig "$iface" >/dev/null 2>&1; then
        echo "No existe la interfaz $iface."; pause; continue
      fi
      printf "Direccion IPv4: "; read ip
      printf "Mascara (ej. 255.255.255.0): "; read mask
      printf "Puerta de enlace: "; read gw
      echo "Interfaz: $iface | IP: $ip | Mascara: $mask | Gateway: $gw"
      printf "Aplicar y guardar? (s/n): "; read confirm
      case "$confirm" in
        s|S)
          ifconfig "$iface" inet "$ip" netmask "$mask" || {
            echo "No se pudo aplicar la IP."; pause; continue;
          }
          sysrc "ifconfig_${iface}=inet ${ip} netmask ${mask}" >/dev/null
          sysrc "defaultrouter=${gw}" >/dev/null
          route -n delete default >/dev/null 2>&1
          route -n add default "$gw"
          if [ $? -eq 0 ]; then
            echo "IP y gateway aplicados y guardados."
          else
            echo "La IP se aplico, pero no se pudo agregar el gateway."
            echo "Verifica que el gateway sea correcto y alcanzable."
          fi ;;
        *) echo "Cancelado." ;;
      esac
      pause ;;
    2)
      printf "Interfaz a consultar [em0]: "; read iface
      [ -n "$iface" ] || iface="$DEFAULT_IF"
      ifconfig "$iface"
      echo
      netstat -rn
      pause ;;
    3) exit 0 ;;
    *) echo "Opcion no valida."; sleep 1 ;;
  esac
done
