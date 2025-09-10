
class Secrets {
  static const publicKey = '1947f6cb05abdddfa8d826889afe9730';
  static const privateKey = '9837f531f67ae02522a8288772e2b7c62423ecd7';

  static void assertConfigured() {
    if (publicKey.isEmpty || privateKey.isEmpty) {
      throw StateError('Marvel API keys missing.');
    }
  }
}
