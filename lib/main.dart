import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// LG 볼트업 웹뷰 앱 진입점
/// 웹(Chrome)에서는 WebView 미지원으로 안내 화면만 표시하여 디버거 타임아웃 방지
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VoltUpApp());
}

/// 앱 루트 위젯
class VoltUpApp extends StatelessWidget {
  const VoltUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LG 볼트업',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // 웹(Chrome)에서는 WebView가 정상 동작하지 않으며 디버거 타임아웃이 발생할 수 있음.
      // Android/iOS에서만 WebView 화면 표시.
      home: kIsWeb ? const _WebUnsupportedPage() : const VoltUpWebViewPage(),
    );
  }
}

/// 웹 브라우저(Chrome 등)에서 실행 시 표시하는 안내 페이지
/// - WebView는 모바일 전용이므로 웹에서는 안내만 표시하여 타임아웃 방지
class _WebUnsupportedPage extends StatelessWidget {
  const _WebUnsupportedPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.phone_android, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 24),
                Text(
                  '이 앱은 Android 또는 iOS에서 실행해 주세요.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Chrome 등 웹 브라우저에서는 WebView를 지원하지 않습니다.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 볼트업 웹뷰 전체 화면 페이지
/// - 전체 화면 WebView, 뒤로가기 처리, 로딩 스피너, 에러 화면, 쿠키/세션 유지
class VoltUpWebViewPage extends StatefulWidget {
  const VoltUpWebViewPage({super.key});

  @override
  State<VoltUpWebViewPage> createState() => _VoltUpWebViewPageState();
}

class _VoltUpWebViewPageState extends State<VoltUpWebViewPage> {
  /// 웹뷰 컨트롤러 (뒤로가기, 로드 등 제어)
  late final WebViewController _controller;

  /// 로딩 중 여부 (onPageStarted / onPageFinished 로 설정)
  bool _isLoading = true;

  /// 에러 발생 여부 (네트워크 없음 또는 로딩 실패)
  bool _hasError = false;

  /// 에러 메시지 (사용자에게 표시)
  String _errorMessage = '';

  /// 웹뷰 대상 URL
  static const String _baseUrl = 'https://voltup-user.vercel.app';

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    _checkConnectivityAndLoad();
  }

  /// WebViewController 생성 및 기본 설정
  /// - JavaScript 활성화, 네비게이션 델리게이트, 쿠키/세션 유지용 기본 설정
  /// return: 설정된 WebViewController
  WebViewController _createController() {
    return WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _hasError = false;
              });
            }
          },
          onWebResourceError: (WebResourceError error) {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _hasError = true;
                _errorMessage = '페이지를 불러오지 못했습니다.\n'
                    '${error.description.isNotEmpty ? error.description : "네트워크를 확인해 주세요."}';
              });
            }
          },
        ),
      );
    // 플랫폼 WebView 기본 설정으로 쿠키·세션이 유지됨 (Android/iOS 공통)
    // 별도 WebViewCookieManager 조작 없이 로그인·세션 유지 가능
  }

  /// 네트워크 연결 확인 후 URL 로드
  /// - 연결 없으면 에러 화면 표시, 있으면 loadRequest 호출
  Future<void> _checkConnectivityAndLoad() async {
    final results = await Connectivity().checkConnectivity();
    final connected = results.any((r) => r != ConnectivityResult.none);

    if (!mounted) return;

    if (!connected) {
      setState(() {
        _hasError = true;
        _isLoading = false;
        _errorMessage = '인터넷에 연결되어 있지 않습니다.\nWi-Fi 또는 모바일 데이터를 확인해 주세요.';
      });
      return;
    }

    setState(() {
      _hasError = false;
      _isLoading = true;
    });
    await _controller.loadRequest(Uri.parse(_baseUrl));
  }

  /// 재시도 버튼 동작: 연결 확인 후 다시 로드
  Future<void> _onRetry() async {
    await _checkConnectivityAndLoad();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        final canGoBack = await _controller.canGoBack();
        if (canGoBack) {
          await _controller.goBack();
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              // 웹뷰 전체 화면
              WebViewWidget(controller: _controller),

              // 로딩 중일 때 네이티브 스피너 오버레이
              if (_isLoading)
                Container(
                  color: Colors.white.withValues(alpha: 0.9),
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(),
                ),

              // 에러 시 커스텀 에러 화면 + 재시도 버튼
              if (_hasError) _buildErrorView(),
            ],
          ),
        ),
      ),
    );
  }

  /// 에러 화면 위젯
  /// return: 에러 메시지와 재시도 버튼이 있는 센터 레이아웃
  Widget _buildErrorView() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 24),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('재시도'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
