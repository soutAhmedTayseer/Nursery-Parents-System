abstract class SplashState {}

class SplashInitial extends SplashState {}

class SplashNavigateToLogin extends SplashState {}

/// A token was already on disk, so the guardian goes straight to the app.
class SplashNavigateToHome extends SplashState {}
