# 🔧 Script de Reparación NAT para WireGuard

## check_nat.sh

Script en Bash para la **comprobación y reparación automática** de la configuración NAT/routing cuando las actualizaciones de contenedores Docker (WireGuard, Tailscale, WGDashboard) rompen la salida a internet de los clientes VPN.

## 🚨 ¿Por qué es necesario este script?

Cuando se actualizan contenedores Docker que manejan VPN (especialmente WireGuard, Tailscale o WGDashboard), es común que se **pierdan las reglas de iptables** necesarias para el correcto funcionamiento del NAT y el routing. Esto provoca que:

- Los clientes VPN **se conecten correctamente** al servidor
- Pero **no tengan acceso a internet** a través del túnel VPN
- El servidor VPN pierda la capacidad de **reenviar tráfico** (forwarding)
- Se rompa la **traducción de direcciones de red** (NAT/MASQUERADE)

### Problemas comunes que soluciona:
- **IP forwarding deshabilitado** después de actualizaciones
- **Reglas MASQUERADE eliminadas** del sistema
- **Reglas FORWARD faltantes** para el tráfico bidireccional
- **Pérdida de conectividad** de clientes VPN tras reinicios de contenedores

## 📦 ¿Qué comprueba y repara?

### 1. **IP Forwarding**
- Verifica que `net.ipv4.ip_forward=1` esté activo
- Lo habilita automáticamente si está desactivado

### 2. **Regla MASQUERADE**
- Comprueba la existencia de: `iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE`
- La añade si no existe para permitir NAT hacia internet

### 3. **Reglas FORWARD (Salida)**
- Verifica: `iptables -A FORWARD -i wg0 -o eth0 -j ACCEPT`
- Permite el tráfico desde la interfaz VPN hacia internet

### 4. **Reglas FORWARD (Entrada)**
- Comprueba: `iptables -A FORWARD -i eth0 -o wg0 -m state --state RELATED,ESTABLISHED -j ACCEPT`
- Permite las respuestas de internet hacia los clientes VPN

## 🛠️ Requisitos

### ⚠️ **Verificación OBLIGATORIA antes de ejecutar**

**1. Identificar tu interfaz WAN (conexión a internet):**
```
ip route show default
```

**Ejemplo de salida:**
```
default via 10.0.2.1 dev eth0 proto dhcp src 10.0.2.15 metric 100
```

En este ejemplo, la interfaz WAN es **`eth0`**. 

**Otros ejemplos comunes:**
- **Oracle Cloud**: `ens3`
- **Google Cloud**: `ens4` 
- **AWS EC2**: `eth0` o `ens5`
- **DigitalOcean**: `eth0`
- **Proxmox VE**: `ens18`
- **VMware**: `ens33`
- **VirtualBox**: `enp0s3`

**2. Modificar el script con tu interfaz:**
```
WAN_IFACE="tu_interfaz_aqui" # Cambiar por la interfaz identificada
```

- **Bash** (presente en todas las distribuciones Linux)
- **iptables** instalado y funcional
- **Permisos de root** (sudo)
- Interfaces de red configuradas:
  - **WAN**: `eth0` (configurable)
  - **VPN**: `wg0` (configurable)

## ⚙️ Configuración

### Variables modificables al inicio del script:
```
WAN_IFACE="eth0" # Interfaz de red hacia internet
WG_IFACE="wg0" # Interfaz de WireGuard/VPN
```

### Personalización para otros servicios VPN:

**Para Tailscale:**
```
WG_IFACE="tailscale0"
```


## 🚀 Instalación y Uso

### 1. **Descargar e instalar**
```
curl -O https://github.com/TrastoRacing/chek-nat/blob/main/check_nat.sh
```
Hacer ejecutable
```
chmod +x check_nat.sh
```
Mover a directorio del sistema (opcional)
```
sudo mv check_nat.sh /usr/local/bin/
```

## ⚠️ Consideraciones Importantes

- **Ejecutar siempre como root/sudo** - Las reglas iptables requieren privilegios administrativos
- **Compatible con Docker** - No interfiere con las reglas propias de Docker
- **Idempotente** - Se puede ejecutar múltiples veces sin efectos adversos
- **Reversible** - Solo añade reglas, no elimina configuración existente

## 🛡️ Seguridad

El script **NO** realiza cambios destructivos:
- ✅ Solo **añade** reglas faltantes
- ✅ **No elimina** reglas existentes
- ✅ **No modifica** configuraciones de Docker
- ✅ **Preserva** reglas personalizadas existentes

