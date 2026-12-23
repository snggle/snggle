// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i43;

import 'package:auto_route/auto_route.dart' as _i35;
import 'package:flutter/material.dart' as _i37;
import 'package:snggle/bloc/pages/bottom_navigation/vaults_wrapper/wallet_details_page/wallet_details_page_cubit.dart'
    as _i51;
import 'package:snggle/bloc/widgets/pinpad/pinpad_keyboard/pinpad_keyboard_state.dart'
    as _i40;
import 'package:snggle/shared/models/entries/entry_model.dart' as _i44;
import 'package:snggle/shared/models/groups/network_group_model.dart' as _i50;
import 'package:snggle/shared/models/mnemonic_model.dart' as _i39;
import 'package:snggle/shared/models/networks/network_template_model.dart'
    as _i46;
import 'package:snggle/shared/models/transactions/ethereum_transaction_model.dart'
    as _i45;
import 'package:snggle/shared/models/transactions/solana_transaction_model.dart'
    as _i48;
import 'package:snggle/shared/models/vaults/vault_model.dart' as _i47;
import 'package:snggle/shared/models/wallets/wallet_model.dart' as _i49;
import 'package:snggle/shared/utils/filesystem_path.dart' as _i42;
import 'package:snggle/views/pages/app_master_key/app_master_key_create_page.dart'
    as _i1;
import 'package:snggle/views/pages/app_master_key/app_master_key_recover_page.dart'
    as _i2;
import 'package:snggle/views/pages/app_master_key/app_master_key_removed_page.dart'
    as _i3;
import 'package:snggle/views/pages/app_master_key/app_master_key_type.dart'
    as _i38;
import 'package:snggle/views/pages/app_pin_page/app_pin_auth_page.dart' as _i4;
import 'package:snggle/views/pages/app_pin_page/app_pin_change_wrapper.dart'
    as _i5;
import 'package:snggle/views/pages/app_pin_page/app_pin_set_up_page.dart'
    as _i6;
import 'package:snggle/views/pages/app_pin_page/app_pin_type.dart' as _i36;
import 'package:snggle/views/pages/bottom_navigation/apps_page.dart' as _i7;
import 'package:snggle/views/pages/bottom_navigation/bottom_navigation_wrapper.dart'
    as _i8;
import 'package:snggle/views/pages/bottom_navigation/entries_wrapper/entries_section_wrapper.dart'
    as _i9;
import 'package:snggle/views/pages/bottom_navigation/entries_wrapper/entry_details_page/entry_details_page.dart'
    as _i12;
import 'package:snggle/views/pages/bottom_navigation/entries_wrapper/entry_list_page/entry_list_page.dart'
    as _i13;
import 'package:snggle/views/pages/bottom_navigation/settings_wrapper/settings_page/privacy_policy_page/privacy_policy_page.dart'
    as _i16;
import 'package:snggle/views/pages/bottom_navigation/settings_wrapper/settings_page/settings_page.dart'
    as _i17;
import 'package:snggle/views/pages/bottom_navigation/settings_wrapper/settings_section_wrapper.dart'
    as _i30;
import 'package:snggle/views/pages/bottom_navigation/vaults_wrapper/network_list_page/network_list_page.dart'
    as _i15;
import 'package:snggle/views/pages/bottom_navigation/vaults_wrapper/transaction_details_page/ethereum_transaction_details_page.dart'
    as _i14;
import 'package:snggle/views/pages/bottom_navigation/vaults_wrapper/transaction_details_page/solana_transaction_details_page.dart'
    as _i18;
import 'package:snggle/views/pages/bottom_navigation/vaults_wrapper/vault_list_page/vault_list_page.dart'
    as _i27;
import 'package:snggle/views/pages/bottom_navigation/vaults_wrapper/vaults_section_wrapper.dart'
    as _i29;
import 'package:snggle/views/pages/bottom_navigation/vaults_wrapper/wallet_connect_page/wallet_connect_page.dart'
    as _i31;
import 'package:snggle/views/pages/bottom_navigation/vaults_wrapper/wallet_details_page/wallet_details_page.dart'
    as _i33;
import 'package:snggle/views/pages/bottom_navigation/vaults_wrapper/wallet_list_page/wallet_list_page.dart'
    as _i34;
import 'package:snggle/views/pages/entry_create_edit/entry_create_edit_page.dart'
    as _i10;
import 'package:snggle/views/pages/entry_create_edit/entry_create_edit_wrapper.dart'
    as _i11;
import 'package:snggle/views/pages/entry_create_edit/entry_page_type.dart'
    as _i41;
import 'package:snggle/views/pages/splash_page.dart' as _i19;
import 'package:snggle/views/pages/two_factor/totp_scan_qr_page/totp_scan_qr_page.dart'
    as _i20;
import 'package:snggle/views/pages/two_factor/totp_secret_page/totp_secret_page.dart'
    as _i21;
import 'package:snggle/views/pages/two_factor/two_factor_options_page/two_factor_options_page.dart'
    as _i22;
import 'package:snggle/views/pages/two_factor/two_factor_wrapper.dart' as _i23;
import 'package:snggle/views/pages/vault_create_recover/vault_create_page/vault_create_page.dart'
    as _i24;
import 'package:snggle/views/pages/vault_create_recover/vault_create_recover_wrapper.dart'
    as _i25;
import 'package:snggle/views/pages/vault_create_recover/vault_init_page/vault_init_page.dart'
    as _i26;
import 'package:snggle/views/pages/vault_create_recover/vault_recover_page/vault_recover_page.dart'
    as _i28;
import 'package:snggle/views/pages/wallet_create_page/wallet_create_page.dart'
    as _i32;

/// generated route for
/// [_i1.AppMasterKeyCreatePage]
class AppMasterKeyCreateRoute extends _i35.PageRouteInfo<void> {
  const AppMasterKeyCreateRoute({List<_i35.PageRouteInfo>? children})
    : super(AppMasterKeyCreateRoute.name, initialChildren: children);

  static const String name = 'AppMasterKeyCreateRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i1.AppMasterKeyCreatePage();
    },
  );
}

/// generated route for
/// [_i2.AppMasterKeyRecoverPage]
class AppMasterKeyRecoverRoute extends _i35.PageRouteInfo<void> {
  const AppMasterKeyRecoverRoute({List<_i35.PageRouteInfo>? children})
    : super(AppMasterKeyRecoverRoute.name, initialChildren: children);

  static const String name = 'AppMasterKeyRecoverRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i2.AppMasterKeyRecoverPage();
    },
  );
}

/// generated route for
/// [_i3.AppMasterKeyRemovedPage]
class AppMasterKeyRemovedRoute extends _i35.PageRouteInfo<void> {
  const AppMasterKeyRemovedRoute({List<_i35.PageRouteInfo>? children})
    : super(AppMasterKeyRemovedRoute.name, initialChildren: children);

  static const String name = 'AppMasterKeyRemovedRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i3.AppMasterKeyRemovedPage();
    },
  );
}

/// generated route for
/// [_i4.AppPinAuthPage]
class AppPinAuthRoute extends _i35.PageRouteInfo<AppPinAuthRouteArgs> {
  AppPinAuthRoute({
    _i36.AppPinType appPinType = _i36.AppPinType.auth,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         AppPinAuthRoute.name,
         args: AppPinAuthRouteArgs(appPinType: appPinType, key: key),
         initialChildren: children,
       );

  static const String name = 'AppPinAuthRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AppPinAuthRouteArgs>(
        orElse: () => const AppPinAuthRouteArgs(),
      );
      return _i4.AppPinAuthPage(appPinType: args.appPinType, key: args.key);
    },
  );
}

class AppPinAuthRouteArgs {
  const AppPinAuthRouteArgs({this.appPinType = _i36.AppPinType.auth, this.key});

  final _i36.AppPinType appPinType;

  final _i37.Key? key;

  @override
  String toString() {
    return 'AppPinAuthRouteArgs{appPinType: $appPinType, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppPinAuthRouteArgs) return false;
    return appPinType == other.appPinType && key == other.key;
  }

  @override
  int get hashCode => appPinType.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i5.AppPinChangeWrapper]
class AppPinChangeRoute extends _i35.PageRouteInfo<void> {
  const AppPinChangeRoute({List<_i35.PageRouteInfo>? children})
    : super(AppPinChangeRoute.name, initialChildren: children);

  static const String name = 'AppPinChangeRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i5.AppPinChangeWrapper();
    },
  );
}

/// generated route for
/// [_i6.AppPinSetUpPage]
class AppPinSetUpRoute extends _i35.PageRouteInfo<AppPinSetUpRouteArgs> {
  AppPinSetUpRoute({
    _i38.AppMasterKeyType? appMasterKeyType,
    _i36.AppPinType appPinType = _i36.AppPinType.setUp,
    _i39.MnemonicModel? mnemonicModel,
    _i40.PinpadKeyboardState initPinpadKeyboardState =
        _i40.PinpadKeyboardState.initPinpadKeyboardState,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         AppPinSetUpRoute.name,
         args: AppPinSetUpRouteArgs(
           appMasterKeyType: appMasterKeyType,
           appPinType: appPinType,
           mnemonicModel: mnemonicModel,
           initPinpadKeyboardState: initPinpadKeyboardState,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'AppPinSetUpRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AppPinSetUpRouteArgs>(
        orElse: () => const AppPinSetUpRouteArgs(),
      );
      return _i6.AppPinSetUpPage(
        appMasterKeyType: args.appMasterKeyType,
        appPinType: args.appPinType,
        mnemonicModel: args.mnemonicModel,
        initPinpadKeyboardState: args.initPinpadKeyboardState,
        key: args.key,
      );
    },
  );
}

class AppPinSetUpRouteArgs {
  const AppPinSetUpRouteArgs({
    this.appMasterKeyType,
    this.appPinType = _i36.AppPinType.setUp,
    this.mnemonicModel,
    this.initPinpadKeyboardState =
        _i40.PinpadKeyboardState.initPinpadKeyboardState,
    this.key,
  });

  final _i38.AppMasterKeyType? appMasterKeyType;

  final _i36.AppPinType appPinType;

  final _i39.MnemonicModel? mnemonicModel;

  final _i40.PinpadKeyboardState initPinpadKeyboardState;

  final _i37.Key? key;

  @override
  String toString() {
    return 'AppPinSetUpRouteArgs{appMasterKeyType: $appMasterKeyType, appPinType: $appPinType, mnemonicModel: $mnemonicModel, initPinpadKeyboardState: $initPinpadKeyboardState, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppPinSetUpRouteArgs) return false;
    return appMasterKeyType == other.appMasterKeyType &&
        appPinType == other.appPinType &&
        mnemonicModel == other.mnemonicModel &&
        initPinpadKeyboardState == other.initPinpadKeyboardState &&
        key == other.key;
  }

  @override
  int get hashCode =>
      appMasterKeyType.hashCode ^
      appPinType.hashCode ^
      mnemonicModel.hashCode ^
      initPinpadKeyboardState.hashCode ^
      key.hashCode;
}

/// generated route for
/// [_i7.AppsPage]
class AppsRoute extends _i35.PageRouteInfo<void> {
  const AppsRoute({List<_i35.PageRouteInfo>? children})
    : super(AppsRoute.name, initialChildren: children);

  static const String name = 'AppsRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i7.AppsPage();
    },
  );
}

/// generated route for
/// [_i8.BottomNavigationWrapper]
class BottomNavigationRoute extends _i35.PageRouteInfo<void> {
  const BottomNavigationRoute({List<_i35.PageRouteInfo>? children})
    : super(BottomNavigationRoute.name, initialChildren: children);

  static const String name = 'BottomNavigationRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i8.BottomNavigationWrapper();
    },
  );
}

/// generated route for
/// [_i9.EntriesSectionWrapper]
class EntriesSectionWrapperRoute extends _i35.PageRouteInfo<void> {
  const EntriesSectionWrapperRoute({List<_i35.PageRouteInfo>? children})
    : super(EntriesSectionWrapperRoute.name, initialChildren: children);

  static const String name = 'EntriesSectionWrapperRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i9.EntriesSectionWrapper();
    },
  );
}

/// generated route for
/// [_i10.EntryCreateEditPage]
class EntryCreateEditRoute
    extends _i35.PageRouteInfo<EntryCreateEditRouteArgs> {
  EntryCreateEditRoute({
    required _i41.EntryPageType entryPageType,
    required _i42.FilesystemPath parentFilesystemPath,
    bool? obscurePasswordBool = true,
    _i43.Future<bool> Function(_i44.EntryModel, _i43.Future<void>)?
    entryCreatedFunction,
    _i44.EntryModel? entryModel,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         EntryCreateEditRoute.name,
         args: EntryCreateEditRouteArgs(
           entryPageType: entryPageType,
           parentFilesystemPath: parentFilesystemPath,
           obscurePasswordBool: obscurePasswordBool,
           entryCreatedFunction: entryCreatedFunction,
           entryModel: entryModel,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'EntryCreateEditRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EntryCreateEditRouteArgs>();
      return _i10.EntryCreateEditPage(
        entryPageType: args.entryPageType,
        parentFilesystemPath: args.parentFilesystemPath,
        obscurePasswordBool: args.obscurePasswordBool,
        entryCreatedFunction: args.entryCreatedFunction,
        entryModel: args.entryModel,
        key: args.key,
      );
    },
  );
}

class EntryCreateEditRouteArgs {
  const EntryCreateEditRouteArgs({
    required this.entryPageType,
    required this.parentFilesystemPath,
    this.obscurePasswordBool = true,
    this.entryCreatedFunction,
    this.entryModel,
    this.key,
  });

  final _i41.EntryPageType entryPageType;

  final _i42.FilesystemPath parentFilesystemPath;

  final bool? obscurePasswordBool;

  final _i43.Future<bool> Function(_i44.EntryModel, _i43.Future<void>)?
  entryCreatedFunction;

  final _i44.EntryModel? entryModel;

  final _i37.Key? key;

  @override
  String toString() {
    return 'EntryCreateEditRouteArgs{entryPageType: $entryPageType, parentFilesystemPath: $parentFilesystemPath, obscurePasswordBool: $obscurePasswordBool, entryCreatedFunction: $entryCreatedFunction, entryModel: $entryModel, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EntryCreateEditRouteArgs) return false;
    return entryPageType == other.entryPageType &&
        parentFilesystemPath == other.parentFilesystemPath &&
        obscurePasswordBool == other.obscurePasswordBool &&
        entryModel == other.entryModel &&
        key == other.key;
  }

  @override
  int get hashCode =>
      entryPageType.hashCode ^
      parentFilesystemPath.hashCode ^
      obscurePasswordBool.hashCode ^
      entryModel.hashCode ^
      key.hashCode;
}

/// generated route for
/// [_i11.EntryCreateEditWrapper]
class EntryCreateEditWrapperRoute extends _i35.PageRouteInfo<void> {
  const EntryCreateEditWrapperRoute({List<_i35.PageRouteInfo>? children})
    : super(EntryCreateEditWrapperRoute.name, initialChildren: children);

  static const String name = 'EntryCreateEditWrapperRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i11.EntryCreateEditWrapper();
    },
  );
}

/// generated route for
/// [_i12.EntryDetailsPage]
class EntryDetailsRoute extends _i35.PageRouteInfo<EntryDetailsRouteArgs> {
  EntryDetailsRoute({
    required _i44.EntryModel entryModel,
    bool newEntryBool = false,
    _i43.Future<void>? creationRouteCompletedFuture,
    _i37.VoidCallback? openingAnimationCompletedVoidCallback,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         EntryDetailsRoute.name,
         args: EntryDetailsRouteArgs(
           entryModel: entryModel,
           newEntryBool: newEntryBool,
           creationRouteCompletedFuture: creationRouteCompletedFuture,
           openingAnimationCompletedVoidCallback:
               openingAnimationCompletedVoidCallback,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'EntryDetailsRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EntryDetailsRouteArgs>();
      return _i12.EntryDetailsPage(
        entryModel: args.entryModel,
        newEntryBool: args.newEntryBool,
        creationRouteCompletedFuture: args.creationRouteCompletedFuture,
        openingAnimationCompletedVoidCallback:
            args.openingAnimationCompletedVoidCallback,
        key: args.key,
      );
    },
  );
}

class EntryDetailsRouteArgs {
  const EntryDetailsRouteArgs({
    required this.entryModel,
    this.newEntryBool = false,
    this.creationRouteCompletedFuture,
    this.openingAnimationCompletedVoidCallback,
    this.key,
  });

  final _i44.EntryModel entryModel;

  final bool newEntryBool;

  final _i43.Future<void>? creationRouteCompletedFuture;

  final _i37.VoidCallback? openingAnimationCompletedVoidCallback;

  final _i37.Key? key;

  @override
  String toString() {
    return 'EntryDetailsRouteArgs{entryModel: $entryModel, newEntryBool: $newEntryBool, creationRouteCompletedFuture: $creationRouteCompletedFuture, openingAnimationCompletedVoidCallback: $openingAnimationCompletedVoidCallback, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EntryDetailsRouteArgs) return false;
    return entryModel == other.entryModel &&
        newEntryBool == other.newEntryBool &&
        creationRouteCompletedFuture == other.creationRouteCompletedFuture &&
        openingAnimationCompletedVoidCallback ==
            other.openingAnimationCompletedVoidCallback &&
        key == other.key;
  }

  @override
  int get hashCode =>
      entryModel.hashCode ^
      newEntryBool.hashCode ^
      creationRouteCompletedFuture.hashCode ^
      openingAnimationCompletedVoidCallback.hashCode ^
      key.hashCode;
}

/// generated route for
/// [_i13.EntryListPage]
class EntryListRoute extends _i35.PageRouteInfo<void> {
  const EntryListRoute({List<_i35.PageRouteInfo>? children})
    : super(EntryListRoute.name, initialChildren: children);

  static const String name = 'EntryListRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i13.EntryListPage();
    },
  );
}

/// generated route for
/// [_i14.EthereumTransactionDetailsPage]
class EthereumTransactionDetailsRoute
    extends _i35.PageRouteInfo<EthereumTransactionDetailsRouteArgs> {
  EthereumTransactionDetailsRoute({
    required _i45.EthereumTransactionModel ethereumTransactionModel,
    required _i46.NetworkTemplateModel networkTemplateModel,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         EthereumTransactionDetailsRoute.name,
         args: EthereumTransactionDetailsRouteArgs(
           ethereumTransactionModel: ethereumTransactionModel,
           networkTemplateModel: networkTemplateModel,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'EthereumTransactionDetailsRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EthereumTransactionDetailsRouteArgs>();
      return _i14.EthereumTransactionDetailsPage(
        ethereumTransactionModel: args.ethereumTransactionModel,
        networkTemplateModel: args.networkTemplateModel,
        key: args.key,
      );
    },
  );
}

class EthereumTransactionDetailsRouteArgs {
  const EthereumTransactionDetailsRouteArgs({
    required this.ethereumTransactionModel,
    required this.networkTemplateModel,
    this.key,
  });

  final _i45.EthereumTransactionModel ethereumTransactionModel;

  final _i46.NetworkTemplateModel networkTemplateModel;

  final _i37.Key? key;

  @override
  String toString() {
    return 'EthereumTransactionDetailsRouteArgs{ethereumTransactionModel: $ethereumTransactionModel, networkTemplateModel: $networkTemplateModel, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EthereumTransactionDetailsRouteArgs) return false;
    return ethereumTransactionModel == other.ethereumTransactionModel &&
        networkTemplateModel == other.networkTemplateModel &&
        key == other.key;
  }

  @override
  int get hashCode =>
      ethereumTransactionModel.hashCode ^
      networkTemplateModel.hashCode ^
      key.hashCode;
}

/// generated route for
/// [_i15.NetworkListPage]
class NetworkListRoute extends _i35.PageRouteInfo<NetworkListRouteArgs> {
  NetworkListRoute({
    required String name,
    required _i47.VaultModel vaultModel,
    required _i42.FilesystemPath filesystemPath,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         NetworkListRoute.name,
         args: NetworkListRouteArgs(
           name: name,
           vaultModel: vaultModel,
           filesystemPath: filesystemPath,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'NetworkListRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NetworkListRouteArgs>();
      return _i15.NetworkListPage(
        name: args.name,
        vaultModel: args.vaultModel,
        filesystemPath: args.filesystemPath,
        key: args.key,
      );
    },
  );
}

class NetworkListRouteArgs {
  const NetworkListRouteArgs({
    required this.name,
    required this.vaultModel,
    required this.filesystemPath,
    this.key,
  });

  final String name;

  final _i47.VaultModel vaultModel;

  final _i42.FilesystemPath filesystemPath;

  final _i37.Key? key;

  @override
  String toString() {
    return 'NetworkListRouteArgs{name: $name, vaultModel: $vaultModel, filesystemPath: $filesystemPath, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NetworkListRouteArgs) return false;
    return name == other.name &&
        vaultModel == other.vaultModel &&
        filesystemPath == other.filesystemPath &&
        key == other.key;
  }

  @override
  int get hashCode =>
      name.hashCode ^
      vaultModel.hashCode ^
      filesystemPath.hashCode ^
      key.hashCode;
}

/// generated route for
/// [_i16.PrivacyPolicyPage]
class PrivacyPolicyRoute extends _i35.PageRouteInfo<void> {
  const PrivacyPolicyRoute({List<_i35.PageRouteInfo>? children})
    : super(PrivacyPolicyRoute.name, initialChildren: children);

  static const String name = 'PrivacyPolicyRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i16.PrivacyPolicyPage();
    },
  );
}

/// generated route for
/// [_i17.SettingsPage]
class SettingsRoute extends _i35.PageRouteInfo<void> {
  const SettingsRoute({List<_i35.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i17.SettingsPage();
    },
  );
}

/// generated route for
/// [_i18.SolanaTransactionDetailsPage]
class SolanaTransactionDetailsRoute
    extends _i35.PageRouteInfo<SolanaTransactionDetailsRouteArgs> {
  SolanaTransactionDetailsRoute({
    required _i48.SolanaTransactionModel solanaTransactionModel,
    required _i46.NetworkTemplateModel networkTemplateModel,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         SolanaTransactionDetailsRoute.name,
         args: SolanaTransactionDetailsRouteArgs(
           solanaTransactionModel: solanaTransactionModel,
           networkTemplateModel: networkTemplateModel,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'SolanaTransactionDetailsRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SolanaTransactionDetailsRouteArgs>();
      return _i18.SolanaTransactionDetailsPage(
        solanaTransactionModel: args.solanaTransactionModel,
        networkTemplateModel: args.networkTemplateModel,
        key: args.key,
      );
    },
  );
}

class SolanaTransactionDetailsRouteArgs {
  const SolanaTransactionDetailsRouteArgs({
    required this.solanaTransactionModel,
    required this.networkTemplateModel,
    this.key,
  });

  final _i48.SolanaTransactionModel solanaTransactionModel;

  final _i46.NetworkTemplateModel networkTemplateModel;

  final _i37.Key? key;

  @override
  String toString() {
    return 'SolanaTransactionDetailsRouteArgs{solanaTransactionModel: $solanaTransactionModel, networkTemplateModel: $networkTemplateModel, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SolanaTransactionDetailsRouteArgs) return false;
    return solanaTransactionModel == other.solanaTransactionModel &&
        networkTemplateModel == other.networkTemplateModel &&
        key == other.key;
  }

  @override
  int get hashCode =>
      solanaTransactionModel.hashCode ^
      networkTemplateModel.hashCode ^
      key.hashCode;
}

/// generated route for
/// [_i19.SplashPage]
class SplashRoute extends _i35.PageRouteInfo<void> {
  const SplashRoute({List<_i35.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i19.SplashPage();
    },
  );
}

/// generated route for
/// [_i20.TotpScanQrPage]
class TotpScanQrRoute extends _i35.PageRouteInfo<TotpScanQrRouteArgs> {
  TotpScanQrRoute({
    required _i44.EntryModel? entryModel,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         TotpScanQrRoute.name,
         args: TotpScanQrRouteArgs(entryModel: entryModel, key: key),
         initialChildren: children,
       );

  static const String name = 'TotpScanQrRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TotpScanQrRouteArgs>();
      return _i20.TotpScanQrPage(entryModel: args.entryModel, key: args.key);
    },
  );
}

class TotpScanQrRouteArgs {
  const TotpScanQrRouteArgs({required this.entryModel, this.key});

  final _i44.EntryModel? entryModel;

  final _i37.Key? key;

  @override
  String toString() {
    return 'TotpScanQrRouteArgs{entryModel: $entryModel, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TotpScanQrRouteArgs) return false;
    return entryModel == other.entryModel && key == other.key;
  }

  @override
  int get hashCode => entryModel.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i21.TotpSecretPage]
class TotpSecretRoute extends _i35.PageRouteInfo<TotpSecretRouteArgs> {
  TotpSecretRoute({
    required bool totpExistsBool,
    required _i44.EntryModel? entryModel,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         TotpSecretRoute.name,
         args: TotpSecretRouteArgs(
           totpExistsBool: totpExistsBool,
           entryModel: entryModel,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'TotpSecretRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TotpSecretRouteArgs>();
      return _i21.TotpSecretPage(
        totpExistsBool: args.totpExistsBool,
        entryModel: args.entryModel,
        key: args.key,
      );
    },
  );
}

class TotpSecretRouteArgs {
  const TotpSecretRouteArgs({
    required this.totpExistsBool,
    required this.entryModel,
    this.key,
  });

  final bool totpExistsBool;

  final _i44.EntryModel? entryModel;

  final _i37.Key? key;

  @override
  String toString() {
    return 'TotpSecretRouteArgs{totpExistsBool: $totpExistsBool, entryModel: $entryModel, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TotpSecretRouteArgs) return false;
    return totpExistsBool == other.totpExistsBool &&
        entryModel == other.entryModel &&
        key == other.key;
  }

  @override
  int get hashCode =>
      totpExistsBool.hashCode ^ entryModel.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i22.TwoFactorOptionsPage]
class TwoFactorOptionsRoute
    extends _i35.PageRouteInfo<TwoFactorOptionsRouteArgs> {
  TwoFactorOptionsRoute({
    required bool totpExistsBool,
    _i44.EntryModel? entryModel,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         TwoFactorOptionsRoute.name,
         args: TwoFactorOptionsRouteArgs(
           totpExistsBool: totpExistsBool,
           entryModel: entryModel,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'TwoFactorOptionsRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TwoFactorOptionsRouteArgs>();
      return _i22.TwoFactorOptionsPage(
        totpExistsBool: args.totpExistsBool,
        entryModel: args.entryModel,
        key: args.key,
      );
    },
  );
}

class TwoFactorOptionsRouteArgs {
  const TwoFactorOptionsRouteArgs({
    required this.totpExistsBool,
    this.entryModel,
    this.key,
  });

  final bool totpExistsBool;

  final _i44.EntryModel? entryModel;

  final _i37.Key? key;

  @override
  String toString() {
    return 'TwoFactorOptionsRouteArgs{totpExistsBool: $totpExistsBool, entryModel: $entryModel, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TwoFactorOptionsRouteArgs) return false;
    return totpExistsBool == other.totpExistsBool &&
        entryModel == other.entryModel &&
        key == other.key;
  }

  @override
  int get hashCode =>
      totpExistsBool.hashCode ^ entryModel.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i23.TwoFactorWrapper]
class TwoFactorRoute extends _i35.PageRouteInfo<void> {
  const TwoFactorRoute({List<_i35.PageRouteInfo>? children})
    : super(TwoFactorRoute.name, initialChildren: children);

  static const String name = 'TwoFactorRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i23.TwoFactorWrapper();
    },
  );
}

/// generated route for
/// [_i24.VaultCreatePage]
class VaultCreateRoute extends _i35.PageRouteInfo<VaultCreateRouteArgs> {
  VaultCreateRoute({
    required _i42.FilesystemPath parentFilesystemPath,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         VaultCreateRoute.name,
         args: VaultCreateRouteArgs(
           parentFilesystemPath: parentFilesystemPath,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'VaultCreateRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<VaultCreateRouteArgs>();
      return _i24.VaultCreatePage(
        parentFilesystemPath: args.parentFilesystemPath,
        key: args.key,
      );
    },
  );
}

class VaultCreateRouteArgs {
  const VaultCreateRouteArgs({required this.parentFilesystemPath, this.key});

  final _i42.FilesystemPath parentFilesystemPath;

  final _i37.Key? key;

  @override
  String toString() {
    return 'VaultCreateRouteArgs{parentFilesystemPath: $parentFilesystemPath, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! VaultCreateRouteArgs) return false;
    return parentFilesystemPath == other.parentFilesystemPath &&
        key == other.key;
  }

  @override
  int get hashCode => parentFilesystemPath.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i25.VaultCreateRecoverWrapper]
class VaultCreateRecoverRoute extends _i35.PageRouteInfo<void> {
  const VaultCreateRecoverRoute({List<_i35.PageRouteInfo>? children})
    : super(VaultCreateRecoverRoute.name, initialChildren: children);

  static const String name = 'VaultCreateRecoverRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i25.VaultCreateRecoverWrapper();
    },
  );
}

/// generated route for
/// [_i26.VaultInitPage]
class VaultInitRoute extends _i35.PageRouteInfo<VaultInitRouteArgs> {
  VaultInitRoute({
    required _i42.FilesystemPath parentFilesystemPath,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         VaultInitRoute.name,
         args: VaultInitRouteArgs(
           parentFilesystemPath: parentFilesystemPath,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'VaultInitRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<VaultInitRouteArgs>();
      return _i26.VaultInitPage(
        parentFilesystemPath: args.parentFilesystemPath,
        key: args.key,
      );
    },
  );
}

class VaultInitRouteArgs {
  const VaultInitRouteArgs({required this.parentFilesystemPath, this.key});

  final _i42.FilesystemPath parentFilesystemPath;

  final _i37.Key? key;

  @override
  String toString() {
    return 'VaultInitRouteArgs{parentFilesystemPath: $parentFilesystemPath, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! VaultInitRouteArgs) return false;
    return parentFilesystemPath == other.parentFilesystemPath &&
        key == other.key;
  }

  @override
  int get hashCode => parentFilesystemPath.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i27.VaultListPage]
class VaultListRoute extends _i35.PageRouteInfo<void> {
  const VaultListRoute({List<_i35.PageRouteInfo>? children})
    : super(VaultListRoute.name, initialChildren: children);

  static const String name = 'VaultListRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i27.VaultListPage();
    },
  );
}

/// generated route for
/// [_i28.VaultRecoverPage]
class VaultRecoverRoute extends _i35.PageRouteInfo<VaultRecoverRouteArgs> {
  VaultRecoverRoute({
    required _i42.FilesystemPath parentFilesystemPath,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         VaultRecoverRoute.name,
         args: VaultRecoverRouteArgs(
           parentFilesystemPath: parentFilesystemPath,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'VaultRecoverRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<VaultRecoverRouteArgs>();
      return _i28.VaultRecoverPage(
        parentFilesystemPath: args.parentFilesystemPath,
        key: args.key,
      );
    },
  );
}

class VaultRecoverRouteArgs {
  const VaultRecoverRouteArgs({required this.parentFilesystemPath, this.key});

  final _i42.FilesystemPath parentFilesystemPath;

  final _i37.Key? key;

  @override
  String toString() {
    return 'VaultRecoverRouteArgs{parentFilesystemPath: $parentFilesystemPath, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! VaultRecoverRouteArgs) return false;
    return parentFilesystemPath == other.parentFilesystemPath &&
        key == other.key;
  }

  @override
  int get hashCode => parentFilesystemPath.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i29.VaultsSectionWrapper]
class VaultsSectionWrapperRoute extends _i35.PageRouteInfo<void> {
  const VaultsSectionWrapperRoute({List<_i35.PageRouteInfo>? children})
    : super(VaultsSectionWrapperRoute.name, initialChildren: children);

  static const String name = 'VaultsSectionWrapperRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i29.VaultsSectionWrapper();
    },
  );
}

/// generated route for
/// [_i30.VaultsSectionWrapper]
class SettingsSectionWrapperRoute extends _i35.PageRouteInfo<void> {
  const SettingsSectionWrapperRoute({List<_i35.PageRouteInfo>? children})
    : super(SettingsSectionWrapperRoute.name, initialChildren: children);

  static const String name = 'SettingsSectionWrapperRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      return const _i30.VaultsSectionWrapper();
    },
  );
}

/// generated route for
/// [_i31.WalletConnectPage]
class WalletConnectRoute extends _i35.PageRouteInfo<WalletConnectRouteArgs> {
  WalletConnectRoute({
    required _i47.VaultModel vaultModel,
    required _i49.WalletModel walletModel,
    required _i46.NetworkTemplateModel networkTemplateModel,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         WalletConnectRoute.name,
         args: WalletConnectRouteArgs(
           vaultModel: vaultModel,
           walletModel: walletModel,
           networkTemplateModel: networkTemplateModel,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'WalletConnectRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<WalletConnectRouteArgs>();
      return _i31.WalletConnectPage(
        vaultModel: args.vaultModel,
        walletModel: args.walletModel,
        networkTemplateModel: args.networkTemplateModel,
        key: args.key,
      );
    },
  );
}

class WalletConnectRouteArgs {
  const WalletConnectRouteArgs({
    required this.vaultModel,
    required this.walletModel,
    required this.networkTemplateModel,
    this.key,
  });

  final _i47.VaultModel vaultModel;

  final _i49.WalletModel walletModel;

  final _i46.NetworkTemplateModel networkTemplateModel;

  final _i37.Key? key;

  @override
  String toString() {
    return 'WalletConnectRouteArgs{vaultModel: $vaultModel, walletModel: $walletModel, networkTemplateModel: $networkTemplateModel, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! WalletConnectRouteArgs) return false;
    return vaultModel == other.vaultModel &&
        walletModel == other.walletModel &&
        networkTemplateModel == other.networkTemplateModel &&
        key == other.key;
  }

  @override
  int get hashCode =>
      vaultModel.hashCode ^
      walletModel.hashCode ^
      networkTemplateModel.hashCode ^
      key.hashCode;
}

/// generated route for
/// [_i32.WalletCreatePage]
class WalletCreateRoute extends _i35.PageRouteInfo<WalletCreateRouteArgs> {
  WalletCreateRoute({
    required _i50.NetworkGroupModel networkGroupModel,
    required _i42.FilesystemPath parentFilesystemPath,
    required _i47.VaultModel vaultModel,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         WalletCreateRoute.name,
         args: WalletCreateRouteArgs(
           networkGroupModel: networkGroupModel,
           parentFilesystemPath: parentFilesystemPath,
           vaultModel: vaultModel,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'WalletCreateRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<WalletCreateRouteArgs>();
      return _i32.WalletCreatePage(
        networkGroupModel: args.networkGroupModel,
        parentFilesystemPath: args.parentFilesystemPath,
        vaultModel: args.vaultModel,
        key: args.key,
      );
    },
  );
}

class WalletCreateRouteArgs {
  const WalletCreateRouteArgs({
    required this.networkGroupModel,
    required this.parentFilesystemPath,
    required this.vaultModel,
    this.key,
  });

  final _i50.NetworkGroupModel networkGroupModel;

  final _i42.FilesystemPath parentFilesystemPath;

  final _i47.VaultModel vaultModel;

  final _i37.Key? key;

  @override
  String toString() {
    return 'WalletCreateRouteArgs{networkGroupModel: $networkGroupModel, parentFilesystemPath: $parentFilesystemPath, vaultModel: $vaultModel, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! WalletCreateRouteArgs) return false;
    return networkGroupModel == other.networkGroupModel &&
        parentFilesystemPath == other.parentFilesystemPath &&
        vaultModel == other.vaultModel &&
        key == other.key;
  }

  @override
  int get hashCode =>
      networkGroupModel.hashCode ^
      parentFilesystemPath.hashCode ^
      vaultModel.hashCode ^
      key.hashCode;
}

/// generated route for
/// [_i33.WalletDetailsPage]
class WalletDetailsRoute extends _i35.PageRouteInfo<WalletDetailsRouteArgs> {
  WalletDetailsRoute({
    required _i47.VaultModel vaultModel,
    required _i50.NetworkGroupModel networkGroupModel,
    required _i49.WalletModel walletModel,
    required _i51.WalletDetailsPageCubit walletDetailsPageCubit,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         WalletDetailsRoute.name,
         args: WalletDetailsRouteArgs(
           vaultModel: vaultModel,
           networkGroupModel: networkGroupModel,
           walletModel: walletModel,
           walletDetailsPageCubit: walletDetailsPageCubit,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'WalletDetailsRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<WalletDetailsRouteArgs>();
      return _i33.WalletDetailsPage(
        vaultModel: args.vaultModel,
        networkGroupModel: args.networkGroupModel,
        walletModel: args.walletModel,
        walletDetailsPageCubit: args.walletDetailsPageCubit,
        key: args.key,
      );
    },
  );
}

class WalletDetailsRouteArgs {
  const WalletDetailsRouteArgs({
    required this.vaultModel,
    required this.networkGroupModel,
    required this.walletModel,
    required this.walletDetailsPageCubit,
    this.key,
  });

  final _i47.VaultModel vaultModel;

  final _i50.NetworkGroupModel networkGroupModel;

  final _i49.WalletModel walletModel;

  final _i51.WalletDetailsPageCubit walletDetailsPageCubit;

  final _i37.Key? key;

  @override
  String toString() {
    return 'WalletDetailsRouteArgs{vaultModel: $vaultModel, networkGroupModel: $networkGroupModel, walletModel: $walletModel, walletDetailsPageCubit: $walletDetailsPageCubit, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! WalletDetailsRouteArgs) return false;
    return vaultModel == other.vaultModel &&
        networkGroupModel == other.networkGroupModel &&
        walletModel == other.walletModel &&
        walletDetailsPageCubit == other.walletDetailsPageCubit &&
        key == other.key;
  }

  @override
  int get hashCode =>
      vaultModel.hashCode ^
      networkGroupModel.hashCode ^
      walletModel.hashCode ^
      walletDetailsPageCubit.hashCode ^
      key.hashCode;
}

/// generated route for
/// [_i34.WalletListPage]
class WalletListRoute extends _i35.PageRouteInfo<WalletListRouteArgs> {
  WalletListRoute({
    required String name,
    required _i47.VaultModel vaultModel,
    required _i42.FilesystemPath filesystemPath,
    required _i50.NetworkGroupModel networkGroupModel,
    _i37.Key? key,
    List<_i35.PageRouteInfo>? children,
  }) : super(
         WalletListRoute.name,
         args: WalletListRouteArgs(
           name: name,
           vaultModel: vaultModel,
           filesystemPath: filesystemPath,
           networkGroupModel: networkGroupModel,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'WalletListRoute';

  static _i35.PageInfo page = _i35.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<WalletListRouteArgs>();
      return _i34.WalletListPage(
        name: args.name,
        vaultModel: args.vaultModel,
        filesystemPath: args.filesystemPath,
        networkGroupModel: args.networkGroupModel,
        key: args.key,
      );
    },
  );
}

class WalletListRouteArgs {
  const WalletListRouteArgs({
    required this.name,
    required this.vaultModel,
    required this.filesystemPath,
    required this.networkGroupModel,
    this.key,
  });

  final String name;

  final _i47.VaultModel vaultModel;

  final _i42.FilesystemPath filesystemPath;

  final _i50.NetworkGroupModel networkGroupModel;

  final _i37.Key? key;

  @override
  String toString() {
    return 'WalletListRouteArgs{name: $name, vaultModel: $vaultModel, filesystemPath: $filesystemPath, networkGroupModel: $networkGroupModel, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! WalletListRouteArgs) return false;
    return name == other.name &&
        vaultModel == other.vaultModel &&
        filesystemPath == other.filesystemPath &&
        networkGroupModel == other.networkGroupModel &&
        key == other.key;
  }

  @override
  int get hashCode =>
      name.hashCode ^
      vaultModel.hashCode ^
      filesystemPath.hashCode ^
      networkGroupModel.hashCode ^
      key.hashCode;
}
