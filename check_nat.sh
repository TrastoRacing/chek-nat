#!/bin/bash
# ╔════════════════════════════════════════════════════════════════════╗
# ║  Script:   check_nat.sh                                             ║
# ║  Autor:    TrastoTech                                                ║
# ║  Descripción: Comprobación y reparación automática de rotura de     ║
# ║               salida a internet tras actualización del contenedor   ║
# ║               wg_dashboard (WireGuard).                             ║
# ║  Nota:     Comprueba primero WAN_IFACE                              ║
# ╚════════════════════════════════════════════════════════════════════╝

set -euo pipefail

# === CONFIGURACIÓN ===
WAN_IFACE="eth0"   
WG_IFACE="wg0"    

echo "=== Comprobando configuración NAT para WireGuard ==="

IPF=$(sysctl -n net.ipv4.ip_forward || echo "0")
if [[ "$IPF" != "1" ]]; then
    echo "[!] ip_forward está desactivado. Activando..."
    sysctl -w net.ipv4.ip_forward=1 >/dev/null
else
    echo "[OK] ip_forward activo"
fi

if ! iptables -t nat -C POSTROUTING -o "$WAN_IFACE" -j MASQUERADE 2>/dev/null; then
    echo "[!] Regla MASQUERADE no encontrada. Añadiendo..."
    iptables -t nat -A POSTROUTING -o "$WAN_IFACE" -j MASQUERADE
else
    echo "[OK] Regla MASQUERADE presente"
fi

if ! iptables -C FORWARD -i "$WG_IFACE" -o "$WAN_IFACE" -j ACCEPT 2>/dev/null; then
    echo "[!] Regla FORWARD $WG_IFACE -> $WAN_IFACE no encontrada. Añadiendo..."
    iptables -A FORWARD -i "$WG_IFACE" -o "$WAN_IFACE" -j ACCEPT
else
    echo "[OK] Regla FORWARD $WG_IFACE -> $WAN_IFACE presente"
fi

if ! iptables -C FORWARD -i "$WAN_IFACE" -o "$WG_IFACE" -m state --state RELATED,ESTABLISHED -j ACCEPT 2>/dev/null; then
    echo "[!] Regla FORWARD $WAN_IFACE -> $WG_IFACE no encontrada. Añadiendo..."
    iptables -A FORWARD -i "$WAN_IFACE" -o "$WG_IFACE" -m state --state RELATED,ESTABLISHED -j ACCEPT
else
    echo "[OK] Regla FORWARD $WAN_IFACE -> $WG_IFACE presente"
fi

echo "=== Comprobación y reparación completadas ==="
