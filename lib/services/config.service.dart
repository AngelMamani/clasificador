import 'package:shared_preferences/shared_preferences.dart';

class ConfigService {
  static const String _serverIpKey = 'server_ip';
  static const String _serverPortKey = 'server_port';
  static const String _defaultIp = '10.244.110.125';
  static const String _defaultPort = '5000';

  /// Obtiene la IP del servidor configurada
  static Future<String> getServerIp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_serverIpKey) ?? _defaultIp;
  }

  /// Obtiene el puerto del servidor configurado
  static Future<String> getServerPort() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_serverPortKey) ?? _defaultPort;
  }

  /// Obtiene la URL completa del servidor
  static Future<String> getServerUrl() async {
    final ip = await getServerIp();
    final port = await getServerPort();
    return 'http://$ip:$port';
  }

  /// Guarda la IP del servidor
  static Future<bool> setServerIp(String ip) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(_serverIpKey, ip);
  }

  /// Guarda el puerto del servidor
  static Future<bool> setServerPort(String port) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(_serverPortKey, port);
  }

  /// Valida si una IP es válida
  static bool isValidIp(String ip) {
    final ipRegex = RegExp(
      r'^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$',
    );
    return ipRegex.hasMatch(ip);
  }

  /// Valida si un puerto es válido
  static bool isValidPort(String port) {
    final portNum = int.tryParse(port);
    return portNum != null && portNum > 0 && portNum <= 65535;
  }
}

