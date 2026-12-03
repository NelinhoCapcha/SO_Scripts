#!/bin/bash
SERVICE="Ethernet"
pause() { echo; read -r -p "Presiona ENTER para volver al menu..." _; }
while true; do
  clear
  echo "=========================================="
  echo "       MENU DE RED - macOS 15"
  echo "=========================================="
  echo "Servicio: $SERVICE"
  echo "1) Configurar IPv4 manual"
  echo "2) Consultar configuracion actual"
  echo "3) Salir"
  read -r -p "Selecciona una opcion: " opt
  case "$opt" in
    1)
      read -r -p "Direccion IPv4: " ip
      read -r -p "Mascara (ej. 255.255.255.0): " mask
      read -r -p "Puerta de enlace: " gw
      echo "IP: $ip | Mascara: $mask | Gateway: $gw"
      read -r -p "Aplicar? (s/n): " confirm
      if [[ "$confirm" =~ ^[sS]$ ]]; then
        sudo networksetup -setmanual "$SERVICE" "$ip" "$mask" "$gw"
        echo "Configuracion enviada. Verifica con la opcion 2."
      else
        echo "Cancelado."
      fi
      pause ;;
    2) networksetup -getinfo "$SERVICE"; pause ;;
    3) exit 0 ;;
    *) echo "Opcion no valida."; sleep 1 ;;
  esac
done
