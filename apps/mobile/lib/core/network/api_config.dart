import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ServerMode {
  localEmulator, // 10.0.2.2:3000
  localLan,      // e.g. 192.168.1.x:3000
  cloudProduction, // syncra-api.vercel.app
}

class ApiConfigState {
  final ServerMode mode;
  final String customLanIp;
  final String activeBaseUrl;
  final int? lastPingLatencyMs;
  final bool isPinging;
  final String? pingStatusMessage;

  const ApiConfigState({
    this.mode = ServerMode.localEmulator,
    this.customLanIp = '192.168.100.22',
    this.activeBaseUrl = 'http://10.0.2.2:3000/api',
    this.lastPingLatencyMs,
    this.isPinging = false,
    this.pingStatusMessage,
  });

  ApiConfigState copyWith({
    ServerMode? mode,
    String? customLanIp,
    String? activeBaseUrl,
    int? lastPingLatencyMs,
    bool? isPinging,
    String? pingStatusMessage,
    bool clearPing = false,
  }) {
    return ApiConfigState(
      mode: mode ?? this.mode,
      customLanIp: customLanIp ?? this.customLanIp,
      activeBaseUrl: activeBaseUrl ?? this.activeBaseUrl,
      lastPingLatencyMs: clearPing ? null : (lastPingLatencyMs ?? this.lastPingLatencyMs),
      isPinging: isPinging ?? this.isPinging,
      pingStatusMessage: clearPing ? null : (pingStatusMessage ?? this.pingStatusMessage),
    );
  }
}

class ApiConfigNotifier extends StateNotifier<ApiConfigState> {
  static const _prefModeKey = 'syncra_server_mode';
  static const _prefLanIpKey = 'syncra_server_lan_ip';

  final Dio _dio;

  ApiConfigNotifier()
      : _dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
        )),
        super(const ApiConfigState()) {
    _loadSavedConfig();
  }

  Future<void> _loadSavedConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeIndex = prefs.getInt(_prefModeKey) ?? ServerMode.localEmulator.index;
      final savedLanIp = prefs.getString(_prefLanIpKey) ?? '192.168.100.22';

      final mode = ServerMode.values[modeIndex.clamp(0, ServerMode.values.length - 1)];
      final baseUrl = _computeBaseUrl(mode, savedLanIp);

      state = state.copyWith(
        mode: mode,
        customLanIp: savedLanIp,
        activeBaseUrl: baseUrl,
      );
    } catch (_) {}
  }

  String _computeBaseUrl(ServerMode mode, String lanIp) {
    switch (mode) {
      case ServerMode.localEmulator:
        return 'http://10.0.2.2:3000/api';
      case ServerMode.localLan:
        final cleanIp = lanIp.trim().replaceAll('http://', '').replaceAll('/api', '').replaceAll(':3000', '');
        return 'http://$cleanIp:3000/api';
      case ServerMode.cloudProduction:
        return 'https://syncra-api.vercel.app/api';
    }
  }

  Future<void> setServerMode(ServerMode mode) async {
    final baseUrl = _computeBaseUrl(mode, state.customLanIp);
    state = state.copyWith(mode: mode, activeBaseUrl: baseUrl, clearPing: true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefModeKey, mode.index);
    await pingServer();
  }

  Future<void> setCustomLanIp(String ip) async {
    final cleanIp = ip.trim();
    final baseUrl = _computeBaseUrl(ServerMode.localLan, cleanIp);
    state = state.copyWith(
      mode: ServerMode.localLan,
      customLanIp: cleanIp,
      activeBaseUrl: baseUrl,
      clearPing: true,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefModeKey, ServerMode.localLan.index);
    await prefs.setString(_prefLanIpKey, cleanIp);
    await pingServer();
  }

  Future<bool> pingServer() async {
    state = state.copyWith(isPinging: true, pingStatusMessage: 'Connecting...');
    final stopwatch = Stopwatch()..start();

    try {
      final pingUrl = '${state.activeBaseUrl}/auth/server-status';
      final response = await _dio.get(pingUrl);
      stopwatch.stop();

      if (response.statusCode == 200) {
        state = state.copyWith(
          isPinging: false,
          lastPingLatencyMs: stopwatch.elapsedMilliseconds,
          pingStatusMessage: 'Connected (${stopwatch.elapsedMilliseconds}ms)',
        );
        return true;
      }
    } catch (e) {
      stopwatch.stop();
      state = state.copyWith(
        isPinging: false,
        lastPingLatencyMs: null,
        pingStatusMessage: 'Offline / Unreachable',
      );
    }
    return false;
  }
}

final apiConfigProvider = StateNotifierProvider<ApiConfigNotifier, ApiConfigState>((ref) {
  return ApiConfigNotifier();
});

final activeBaseUrlProvider = Provider<String>((ref) {
  return ref.watch(apiConfigProvider).activeBaseUrl;
});
