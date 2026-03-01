// lib/services/api.dart
import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'auth_storage.dart';
import 'package:uuid/uuid.dart';

class Api {
  // Set your backend base URL (no trailing slash)
  static String baseUrl = 'https://bashdatasub.infinityfreeapp.com/api';

  // Singleton
  static final Api _instance = Api._internal();
  factory Api() => _instance;
  Api._internal() {
    _dio = Dio(BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20)))
      ..interceptors
          .add(InterceptorsWrapper(onRequest: (options, handler) async {
        final token = await AuthStorage.readToken();
        options.headers['Content-Type'] = 'application/json';
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        return handler.next(options);
      }, onError: (e, handler) {
        return handler.next(e);
      }));
  }

  late final Dio _dio;
  final Uuid _uuid = const Uuid();

  // ---------- Helpers ----------
  String generateRequestId() {
    // combination of timestamp + uuid segment
    final ts = DateTime.now().millisecondsSinceEpoch;
    final short = _uuid.v4().split('-').first;
    return 'REQ$ts$short';
  }

  ApiResponse _mapResponse(Response resp) {
    try {
      final body = resp.data;
      // Accept Map or already decoded JSON
      if (body is Map<String, dynamic>) {
        return ApiResponse.fromMap(body);
      } else if (body is String) {
        final m = jsonDecode(body);
        return ApiResponse.fromMap(m);
      } else {
        return ApiResponse(false, 'Unexpected response format', body);
      }
    } catch (e) {
      return ApiResponse(false, 'Invalid response: $e', null);
    }
  }

  // POST wrapper
  Future<ApiResponse> _post(String path, Map<String, dynamic> payload) async {
    try {
      final r = await _dio.post(path, data: payload);
      return _mapResponse(r);
    } on DioException catch (e) {
      final msg = e.response?.data?.toString() ?? e.message;
      return ApiResponse(false, 'Network error: $msg', null);
    } catch (e) {
      return ApiResponse(false, 'Unexpected error: $e', null);
    }
  }

  // GET wrapper
  Future<ApiResponse> _get(String path, [Map<String, dynamic>? query]) async {
    try {
      final r = await _dio.get(path, queryParameters: query);
      return _mapResponse(r);
    } on DioException catch (e) {
      final msg = e.response?.data?.toString() ?? e.message;
      return ApiResponse(false, 'Network error: $msg', null);
    } catch (e) {
      return ApiResponse(false, 'Unexpected error: $e', null);
    }
  }

  // ---------- Authentication ----------
  Future<ApiResponse> register(
      {required String name,
      required String phone,
      String? email,
      required String pin}) async {
    final res = await _post('register.php',
        {'name': name, 'phone': phone, 'email': email ?? '', 'pin': pin});
    if (res.success && res.data != null && res.data['token'] != null) {
      await AuthStorage.saveToken(res.data['token']);
    }
    return res;
  }

  Future<ApiResponse> login(
      {required String phone, required String pin}) async {
    final res = await _post('login.php', {'phone': phone, 'pin': pin});
    if (res.success && res.data != null && res.data['token'] != null) {
      await AuthStorage.saveToken(res.data['token']);
    }
    return res;
  }

  Future<void> logout() async {
    await AuthStorage.clearToken();
  }

  Future<ApiResponse> changePin({
    required String oldPin,
    required String newPin,
  }) async {
    return await _post('change_pin.php', {
      'old_pin': oldPin,
      'new_pin': newPin,
    });
  }

  Future<ApiResponse> sendForgotPinOtp({required String phone}) async {
    return await _post('forgot_pin_otp.php', {'phone': phone});
  }

  Future<ApiResponse> resetPin({
    required String phone,
    required String otp,
    required String newPin,
  }) async {
    return await _post('reset_pin.php', {
      'phone': phone,
      'otp': otp,
      'new_pin': newPin,
    });
  }

  Future<ApiResponse> profile() async => await _get('profile.php');

  // ---------- Variations / Plans ----------
  Future<ApiResponse> getVariations(String serviceId) async {
    return await _post('get_variations.php', {'service_id': serviceId});
  }

  // ---------- Purchases ----------
  Future<ApiResponse> purchaseData({
    required String network,
    required String variationId,
    required String phone,
    required double amount,
  }) async {
    final payload = {
      'network': network,
      'variation_id': variationId,
      'phone': phone,
      'amount': amount,
      'request_id': generateRequestId(),
    };
    return await _post('data.php', payload);
  }

  Future<ApiResponse> purchaseAirtime({
    required String network,
    required String phone,
    required double amount,
  }) async {
    final payload = {
      'network': network,
      'phone': phone,
      'amount': amount,
      'request_id': generateRequestId(),
    };
    return await _post('airtime.php', payload);
  }

  Future<ApiResponse> purchaseCable({
    required String provider,
    required String planId,
    required String smartcard,
    required double amount,
  }) async {
    final payload = {
      'provider': provider,
      'plan': planId,
      'smartcard': smartcard,
      'amount': amount,
      'request_id': generateRequestId(),
    };
    return await _post('cable.php', payload);
  }

  Future<ApiResponse> purchaseElectricity({
    required String disco,
    required String meter,
    required double amount,
  }) async {
    final payload = {
      'disco': disco,
      'meter': meter,
      'amount': amount,
      'request_id': generateRequestId(),
    };
    return await _post('electricity.php', payload);
  }

  Future<ApiResponse> purchaseEpins({
    required String serviceId,
    required int quantity,
    required double amount,
  }) async {
    final payload = {
      'service_id': serviceId,
      'quantity': quantity,
      'amount': amount,
      'request_id': generateRequestId(),
    };
    return await _post('exam_pin.php', payload);
  }

  Future<ApiResponse> airtimeToCash({
    required String network,
    required String phone,
    required double amount,
  }) async {
    final payload = {
      'network': network,
      'phone': phone,
      'amount': amount,
      'request_id': generateRequestId(),
    };
    return await _post('airtime_to_cash.php', payload);
  }

  // ---------- Wallet ----------
  Future<ApiResponse> fundWallet({required double amount}) async {
    final payload = {'amount': amount, 'request_id': generateRequestId()};
    return await _post('wallet_fund.php', payload);
  }

  Future<double> getWalletBalance() async {
    final res = await _get('wallet_balance.php');
    if (res.success) {
      return double.tryParse(res.data['balance'].toString()) ?? 0;
    }
    return 0;
  }

  Future<ApiResponse> getTransactions() async => await _get('transactions.php');

  // ---------- Utility (verify customer, send bulk sms, etc.) ----------
  Future<ApiResponse> verifyCustomer(
      {required Map<String, dynamic> payload}) async {
    return await _post('verify_customer.php', payload);
  }

  Future<ApiResponse> sendBulkSms(
      {required String numbersCsv,
      required String message,
      String? sender}) async {
    final payload = {
      'numbers': numbersCsv,
      'message': message,
      'sender': sender ?? ''
    };
    return await _post('send_bulk_sms.php', payload);
  }

  // ---------- Static wrappers for dev convenience ----------
  static Future<ApiResponse> getVariationsStatic(String serviceId) =>
      _instance.getVariations(serviceId);
  static Future<ApiResponse> purchaseDataStatic({
    required String network,
    required String variationId,
    required String phone,
    required double amount,
  }) =>
      _instance.purchaseData(
          network: network,
          variationId: variationId,
          phone: phone,
          amount: amount);

  // add more static wrappers if you prefer static access
}

// ---------- ApiResponse class ----------
class ApiResponse {
  final bool success;
  final String message;
  final dynamic data;
  ApiResponse(this.success, this.message, this.data);

  factory ApiResponse.fromMap(Map m) {
    final status = m['status'];
    final bool ok = (status == 'success' || status == true || status == 1);
    final msg = (m['message'] ?? m['msg'] ?? '');
    final data = m['data'] ?? m['user'] ?? m;
    return ApiResponse(ok, msg is String ? msg : msg.toString(), data);
  }
}
