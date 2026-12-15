import 'package:equatable/equatable.dart';
import 'package:snggle/shared/models/passkeys/passkey_model.dart';

class EntryDetailsPageState extends Equatable {
  final bool loadingBool;
  final List<PasskeyModel> passkeys;

  const EntryDetailsPageState({
    this.loadingBool = false,
    this.passkeys = const <PasskeyModel>[],
  });

  const EntryDetailsPageState.loading()
      : loadingBool = true,
        passkeys = const <PasskeyModel>[];

  EntryDetailsPageState copyWith({
    bool? loadingBool,
    List<PasskeyModel>? passkeys,
  }) {
    return EntryDetailsPageState(
      loadingBool: loadingBool ?? this.loadingBool,
      passkeys: passkeys ?? this.passkeys,
    );
  }

  @override
  List<Object> get props => <Object>[loadingBool, passkeys];
}
