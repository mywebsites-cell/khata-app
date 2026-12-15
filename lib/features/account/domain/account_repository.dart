abstract interface class AccountRepository {
  Future<void> ensureAccountExists(String accountId);
}
