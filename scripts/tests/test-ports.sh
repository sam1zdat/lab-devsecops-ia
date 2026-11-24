#!/usr/bin/env bash
# Test en masse de la liste blanche des ports (règle 8).
# Sort en 0 si tous les cas passent. Affiche chaque cas en échec.
set -uo pipefail
ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/ports.sh
source "$ICI/../lib/ports.sh"

cas=0
echecs=0

attendu() { # attendu oui|non PROTO ADRESSE
  local voulu="$1" proto="$2" adresse="$3" obtenu=non
  port_autorise "$proto" "$adresse" && obtenu=oui
  cas=$((cas + 1))
  if [[ "$obtenu" != "$voulu" ]]; then
    echecs=$((echecs + 1))
    printf 'ECHEC : %s %s -> %s (attendu : %s)\n' "$proto" "$adresse" "$obtenu" "$voulu"
  fi
}

PORTS=(1 21 22 23 53 68 80 323 443 2222 3000 5432 6379 8000 8080 8443 9000 11434 22022 65535)

# 1. Boucle locale : toujours autorisée, quels que soient le port et le protocole.
BOUCLES=("127.0.0.1" "127.0.0.53%lo" "127.0.0.54" "127.255.255.254" "127.1.2.3%lo" "[::1]" "[::1]%lo")
for h in "${BOUCLES[@]}"; do
  for p in "${PORTS[@]}"; do
    attendu oui tcp "$h:$p"
    attendu oui udp "$h:$p"
  done
done

# 2. Hôtes publics, privés ou déguisés : refusés, sauf les deux exceptions nommées.
AILLEURS=(
  "0.0.0.0" "*" "[::]" "[::]%eth0"
  "10.42.1.4" "10.42.1.4%eth0" "172.17.0.1" "172.18.0.1%br-lab" "192.168.1.10" "169.254.169.254"
  "128.0.0.1" "126.255.255.255" "1.127.0.0" "12.7.0.0" "20.199.0.1"
  "[::ffff:127.0.0.1]" "[::ffff:7f00:1]" "[fe80::1]%eth0" "[fd00::1]" "[2001:db8::1]" "[::2]" "[::11]"
  # Formes piégées : ressemblent à la boucle locale sans en être.
  "1127.0.0.1" "127.0.0.1.5" "127.0.0" "127.0.0.256" "127.0.0.01" "0127.0.0.1" "127.0.0.1 " " 127.0.0.1"
  "127.0.0.1.evil" "localhost" "127.0.0.1%lo%eth0x" "[127.0.0.1" "::1" "[::1" "[[::1]]" "" "[]"
  "0x7f.0.0.1" "2130706433" "127。0。0。1"
)
for h in "${AILLEURS[@]}"; do
  for p in "${PORTS[@]}"; do
    for proto in tcp udp; do
      voulu=non
      # Exception SSH : tcp 22 sur toutes les interfaces.
      if [[ "$proto" == tcp && "$p" == 22 ]]; then
        case "$h" in "0.0.0.0" | "*" | "[::]" | "[::]%eth0") voulu=oui ;; esac
      fi
      # Exception DHCP : udp 68 sur une adresse IPv4 bien formée.
      if [[ "$proto" == udp && "$p" == 68 ]]; then
        case "$h" in
          "0.0.0.0" | "10.42.1.4" | "10.42.1.4%eth0" | "172.17.0.1" | "172.18.0.1%br-lab" | \
            "192.168.1.10" | "169.254.169.254" | "128.0.0.1" | "126.255.255.255" | "1.127.0.0" | \
            "12.7.0.0" | "20.199.0.1") voulu=oui ;;
        esac
      fi
      # « ::1 » sans crochets : ss ne l'écrit jamais ainsi, mais l'hôte est bien la boucle.
      # « ::1:PORT » se lit hôte « ::1 », donc autorisé. On le note comme tel.
      [[ "$h" == "::1" ]] && voulu=oui
      # « 127.0.0.1%lo%eth0x » : le suffixe d'interface est retiré, l'hôte reste la boucle.
      [[ "$h" == "127.0.0.1%lo%eth0x" ]] && voulu=oui
      attendu "$voulu" "$proto" "$h:$p"
    done
  done
done

# 3. Balayage : toutes les adresses X.0.0.1 et 127.X.0.1, port 8000.
for x in $(seq 0 255); do
  if [[ "$x" == 127 ]]; then attendu oui tcp "$x.0.0.1:8000"; else attendu non tcp "$x.0.0.1:8000"; fi
  attendu oui tcp "127.$x.0.1:8000"
done

# 4. Ports et protocoles mal formés : refusés, même sur la boucle locale.
for p in 0 00 022 65536 99999 123456 -1 "22 " " 22" 2a "" "22;id" '$(id)' "8000/tcp"; do
  attendu non tcp "127.0.0.1:$p"
  attendu non tcp "0.0.0.0:$p"
done
for proto in TCP Udp sctp raw "" "tcp " "tcp6" "u"; do
  attendu non "$proto" "127.0.0.1:8000"
  attendu non "$proto" "0.0.0.0:22"
done
attendu non tcp "127.0.0.1"
attendu non tcp ""

printf 'test-ports : %d cas, %d échec(s)\n' "$cas" "$echecs"
[[ "$echecs" -eq 0 ]]
