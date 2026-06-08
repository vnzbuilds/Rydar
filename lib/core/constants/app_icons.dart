/// Bundled PNG brand marks (assets/icons/).
abstract final class AppIcons {
  static const rydar = 'assets/icons/rydar.png';
  static const angkas = 'assets/icons/angkas.png';
  static const joyride = 'assets/icons/joyride.png';
  static const moveit = 'assets/icons/moveit.png';

  static String? providerLogo(String providerCode) {
    switch (providerCode.toLowerCase()) {
      case 'angkas':
        return angkas;
      case 'joyride':
        return joyride;
      case 'moveit':
        return moveit;
      default:
        return null;
    }
  }
}
