typedef AccountMenuData = Map<String, Object?>;

abstract interface class AccountMenuGateway {
  Future<AccountMenuData> load();
  Future<AccountMenuData> save(AccountMenuData values);
}

enum AccountOperation {
  topUp,
  changePassword,
  signOutOtherDevices,
  linkedAccount,
  responsiblePlay,
  takeBreak,
  deleteAccount,
  supportMessage,
}

abstract interface class AccountOperations {
  Future<void> submit(AccountOperation operation, AccountMenuData values);
}

abstract interface class AddAccountSession {
  Future<void> requestCode(String phone);
  Future<void> verifyAndSwitch(String code);
  void dispose();
}
