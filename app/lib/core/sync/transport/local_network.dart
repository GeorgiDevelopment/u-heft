import 'dart:io';

/// Nur Adressen im lokalen Netz: Loopback, Link-Local und private IPv4-Netze (RFC 1918). Der Familien-Sync spricht
/// nie mit Adressen im Internet.
bool isLocalAddress(InternetAddress ip) {
  if (ip.isLoopback || ip.isLinkLocal) return true;
  final b = ip.rawAddress;
  if (ip.type == InternetAddressType.IPv4) {
    return b[0] == 10 || (b[0] == 172 && b[1] >= 16 && b[1] < 32) || (b[0] == 192 && b[1] == 168);
  }
  // IPv6 Unique Local Addresses fc00::/7
  return ip.type == InternetAddressType.IPv6 && (b[0] & 0xfe) == 0xfc;
}

bool isLocalHost(String host) {
  final ip = InternetAddress.tryParse(host);
  return ip != null && isLocalAddress(ip);
}

/// Eigene IPv4-Adressen im lokalen Netz (WLAN, Hotspot) für den QR-Code.
Future<List<String>> localIPv4Addresses() async {
  final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
  return [
    for (final i in interfaces)
      for (final a in i.addresses)
        if (!a.isLoopback && isLocalAddress(a)) a.address,
  ];
}
