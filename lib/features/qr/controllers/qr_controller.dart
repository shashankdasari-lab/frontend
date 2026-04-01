import 'package:flutter/foundation.dart';
import '../../../core/constants/app_strings.dart';

/// QR Data Model
class QRData {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String userRole;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool isValid;

  QRData({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userRole,
    required this.createdAt,
    required this.expiresAt,
    required this.isValid,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  String toJson() {
    return '$id|$userId|$userName|$userEmail|$userRole|${createdAt.toIso8601String()}|${expiresAt.toIso8601String()}';
  }

  factory QRData.fromJson(String json) {
    final parts = json.split('|');
    return QRData(
      id: parts[0],
      userId: parts[1],
      userName: parts[2],
      userEmail: parts[3],
      userRole: parts[4],
      createdAt: DateTime.parse(parts[5]),
      expiresAt: DateTime.parse(parts[6]),
      isValid: true,
    );
  }
}

/// QR Scan Result Model
class QRScanResult {
  final bool success;
  final QRData? qrData;
  final String message;
  final DateTime scannedAt;

  QRScanResult({
    required this.success,
    this.qrData,
    required this.message,
    required this.scannedAt,
  });
}

/// QR Controller - Manages QR generation and scanning
class QRController extends ChangeNotifier {
  String? _currentUserId;
  String? _currentUserName;
  String? _currentUserEmail;
  String? _currentUserRole;

  QRData? _currentQRData;
  List<QRScanResult> _scanHistory = [];

  String? get currentUserId => _currentUserId;
  String? get currentUserName => _currentUserName;
  String? get currentUserEmail => _currentUserEmail;
  String? get currentUserRole => _currentUserRole;

  QRData? get currentQRData => _currentQRData;
  List<QRScanResult> get scanHistory => _scanHistory;

  QRController() {
    _initializeDummyData();
  }

  void _initializeDummyData() {
    // Dummy user data
    _currentUserId = 'USR-001';
    _currentUserName = AppStrings.dummyPersonnelList[0]['name'] ?? 'John Doe';
    _currentUserEmail = 'personnel@sentrix.com';
    _currentUserRole = 'personnel';

    // Generate initial QR
    generateQRCode();

    // Initialize with dummy scan history
    _scanHistory = List.generate(3, (index) {
      final scanTime = DateTime.now().subtract(Duration(hours: index + 1));
      return QRScanResult(
        success: true,
        qrData: QRData(
          id: 'QR-${index + 1}',
          userId: 'USR-00${index + 2}',
          userName: AppStrings.dummyUserNames[index],
          userEmail: '${AppStrings.dummyUserNames[index].toLowerCase().replaceAll(' ', '')}@sentrix.com',
          userRole: 'personnel',
          createdAt: scanTime,
          expiresAt: scanTime.add(const Duration(hours: 24)),
          isValid: true,
        ),
        message: 'Successfully scanned QR code',
        scannedAt: scanTime,
      );
    });
  }

  /// Generate new QR code for current user
  void generateQRCode() {
    final now = DateTime.now();
    _currentQRData = QRData(
      id: 'QR-${DateTime.now().millisecondsSinceEpoch}',
      userId: _currentUserId!,
      userName: _currentUserName!,
      userEmail: _currentUserEmail!,
      userRole: _currentUserRole!,
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
      isValid: true,
    );
    notifyListeners();
  }

  /// Refresh/regenerate QR code
  void refreshQRCode() {
    generateQRCode();
    notifyListeners();
  }

  /// Simulate scanning a QR code
  Future<QRScanResult> scanQRCode(String scannedData) async {
    await Future.delayed(const Duration(seconds: 2));

    try {
      final qrData = QRData.fromJson(scannedData);

      final result = QRScanResult(
        success: !qrData.isExpired,
        qrData: qrData,
        message: qrData.isExpired
            ? 'QR code has expired'
            : 'Successfully scanned QR code for ${qrData.userName}',
        scannedAt: DateTime.now(),
      );

      _scanHistory.insert(0, result);
      notifyListeners();

      return result;
    } catch (e) {
      final result = QRScanResult(
        success: false,
        message: 'Invalid QR code',
        scannedAt: DateTime.now(),
      );

      _scanHistory.insert(0, result);
      notifyListeners();

      return result;
    }
  }

  /// Get scan history
  List<QRScanResult> getScanHistory({int limit = 10}) {
    return _scanHistory.take(limit).toList();
  }

  /// Clear scan history
  void clearScanHistory() {
    _scanHistory.clear();
    notifyListeners();
  }

  /// Get detailed info about a scan result
  String getDetailedScanInfo(QRScanResult result) {
    if (!result.success || result.qrData == null) {
      return 'Invalid scan: ${result.message}';
    }

    final qr = result.qrData!;
    return '''
User: ${qr.userName}
Email: ${qr.userEmail}
Role: ${qr.userRole}
Scanned: ${result.scannedAt.toString()}
Created: ${qr.createdAt.toString()}
Expires: ${qr.expiresAt.toString()}
''';
  }

  /// Convert QR data to displayable format
  String getQRDisplayData() {
    if (_currentQRData == null) return '';
    return _currentQRData!.toJson();
  }

  /// Check if current QR is valid
  bool isCurrentQRValid() {
    return _currentQRData != null && !_currentQRData!.isExpired;
  }

  /// Get time until current QR expires
  Duration? getTimeToExpiry() {
    if (_currentQRData == null) return null;
    final now = DateTime.now();
    if (now.isAfter(_currentQRData!.expiresAt)) {
      return Duration.zero;
    }
    return _currentQRData!.expiresAt.difference(now);
  }

  /// Format expiry time for display
  String getFormattedExpiryTime() {
    final timeLeft = getTimeToExpiry();
    if (timeLeft == null || timeLeft.inSeconds <= 0) {
      return 'Expired';
    }

    if (timeLeft.inHours > 0) {
      return '${timeLeft.inHours}h ${timeLeft.inMinutes.remainder(60)}m left';
    } else if (timeLeft.inMinutes > 0) {
      return '${timeLeft.inMinutes}m left';
    } else {
      return '${timeLeft.inSeconds}s left';
    }
  }

  /// Share QR code (dummy implementation)
  Future<void> shareQRCode() async {
    await Future.delayed(const Duration(milliseconds: 500));
    // In real app, would use sharing plugin
  }

  /// Export scan history
  String exportScanHistory() {
    final buffer = StringBuffer();
    buffer.writeln('QR Scan History - Generated ${DateTime.now()}');
    buffer.writeln('===========================================');

    for (var result in _scanHistory) {
      buffer.writeln('\nScan Time: ${result.scannedAt}');
      buffer.writeln('Status: ${result.success ? 'SUCCESS' : 'FAILED'}');
      if (result.qrData != null) {
        final qr = result.qrData!;
        buffer.writeln('User: ${qr.userName} (${qr.userEmail})');
        buffer.writeln('Role: ${qr.userRole}');
        buffer.writeln('QR ID: ${qr.id}');
      }
      buffer.writeln('Message: ${result.message}');
    }

    return buffer.toString();
  }
}
