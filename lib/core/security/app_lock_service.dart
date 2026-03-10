class AppLockService {
  static bool isUnlocked = false;

  static void lock() {
    isUnlocked = false;
  }

  static void unlock() {
    isUnlocked = true;
  }
}
