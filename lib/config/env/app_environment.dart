/// The build flavors of the app. Names must match the native flavor names
/// (Android `productFlavors`, iOS schemes) and the `env/.env.<name>` files.
enum AppEnvironment {
  development,
  staging,
  production;

  bool get isDevelopment => this == AppEnvironment.development;
  bool get isStaging => this == AppEnvironment.staging;
  bool get isProduction => this == AppEnvironment.production;
}
