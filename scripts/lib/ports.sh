#!/usr/bin/env bash
# Liste blanche des ports en écoute (règles 8 et 18).
# À charger avec « source ». Testé en masse par scripts/tests/test-ports.sh.
#
# port_autorise PROTO ADRESSE_LOCALE
#   PROTO           : tcp ou udp
#   ADRESSE_LOCALE  : la colonne « Local Address:Port » de « ss -Hlntu »
#   Retour 0 si l'écoute est autorisée, 1 sinon. Tout ce qui n'est pas reconnu est refusé.
#
# Autorisé :
#   - toute écoute sur la boucle locale : 127.0.0.0/8 ou ::1 ;
#   - SSH : tcp, port 22, sur 0.0.0.0, :: ou * ;
#   - le client DHCP : udp, port 68, sur une adresse IPv4 (nécessaire au réseau Azure,
#     non joignable de l'extérieur : le NSG ne laisse entrer que SSH).

_OCTET='(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])'
_RE_BOUCLE="^127\.${_OCTET}\.${_OCTET}\.${_OCTET}\$"
_RE_IPV4="^${_OCTET}\.${_OCTET}\.${_OCTET}\.${_OCTET}\$"

port_autorise() {
  local proto="${1:-}" locale="${2:-}" hote port

  [[ "$proto" == tcp || "$proto" == udp ]] || return 1
  [[ "$locale" == *:* ]] || return 1

  port="${locale##*:}"
  hote="${locale%:*}"
  [[ "$port" =~ ^[1-9][0-9]{0,4}$ ]] || return 1
  (( port <= 65535 )) || return 1

  # Retire le suffixe d'interface (127.0.0.53%lo), puis les crochets IPv6 ([::1]).
  hote="${hote%%\%*}"
  if [[ "$hote" == \[*\] ]]; then
    hote="${hote#\[}"
    hote="${hote%\]}"
  fi

  [[ "$hote" =~ $_RE_BOUCLE ]] && return 0
  [[ "$hote" == "::1" ]] && return 0

  if [[ "$proto" == tcp && "$port" == 22 ]]; then
    [[ "$hote" == "0.0.0.0" || "$hote" == "::" || "$hote" == "*" ]] && return 0
  fi

  if [[ "$proto" == udp && "$port" == 68 ]]; then
    [[ "$hote" =~ $_RE_IPV4 ]] && return 0
  fi

  return 1
}
