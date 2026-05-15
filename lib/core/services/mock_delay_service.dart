class MockDelayService {
  const MockDelayService._();

  static Future<void> brief() {
    return Future<void>.delayed(const Duration(milliseconds: 700));
  }

  static Future<void> medium() {
    return Future<void>.delayed(const Duration(milliseconds: 1200));
  }
}
