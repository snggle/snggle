import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:snggle/infra/services/passkey_registration_service.dart';
import 'package:snggle/shared/models/passkeys/passkey_registration_context.dart';
import 'package:snggle/shared/models/passkeys/passkey_registration_result.dart';
import 'package:snggle/shared/native/passkey_create/native_passkey_create.dart';
import 'package:snggle/shared/native/passkey_create/passkey_create_context.dart';
import 'package:snggle/shared/utils/passkey/passkey_registration_response_builder.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog_option.dart';

@RoutePage()
class PasskeyCreatePage extends StatefulWidget {
  final int entryId;

  const PasskeyCreatePage({
    required this.entryId,
    super.key,
  });

  @override
  State<PasskeyCreatePage> createState() => _PasskeyCreatePageState();
}

class _PasskeyCreatePageState extends State<PasskeyCreatePage> {
  PasskeyCreateContext? _passkeyCreateContext;
  String? _error;
  bool _loadingBool = false;

  bool get _createAvailableBool => !_loadingBool && _passkeyCreateContext != null && _error == null;

  @override
  void initState() {
    super.initState();
    _loadContext();
  }

  Future<void> _loadContext() async {
    try {
      PasskeyCreateContext passkeyCreateContext = await NativePasskeyCreate.getContext();

      if (!mounted) {
        return;
      }

      setState(() {
        _passkeyCreateContext = passkeyCreateContext;
      });
    } catch (e) {
      debugPrint('Failed to load passkey context: $e');

      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Failed to load passkey request.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    TextTheme textTheme = Theme.of(context).textTheme;
    bool contextLoadingBool = _passkeyCreateContext == null && _error == null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _cancel();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CustomDialog(
            title: _getRpId(),
            titleContentSpacing: 16,
            contentOptionsSpacing: 24,
            content: contextLoadingBool
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'CREATE PASSKEY',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Create a passkey for the selected entry.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                      if (_error != null) ...<Widget>[
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(color: Colors.red),
                        ),
                      ],
                    ],
                  ),
            options: <CustomDialogOption>[
              CustomDialogOption(
                label: 'Cancel',
                onPressed: _loadingBool ? null : _cancel,
              ),
              if (!contextLoadingBool && _error == null)
                CustomDialogOption(
                  label: _loadingBool ? 'Creating...' : 'Create',
                  onPressed: _createAvailableBool ? _createPasskey : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRpId() {
    String? origin = _passkeyCreateContext?.origin;
    if (origin == null || origin.isEmpty) {
      return 'PASSKEY';
    }
    return Uri.tryParse(origin)?.host ?? 'PASSKEY';
  }

  Future<void> _cancel() async {
    if (_loadingBool) {
      return;
    }
    await NativePasskeyCreate.cancel();
  }

  Future<void> _createPasskey() async {
    PasskeyCreateContext? createContext = _passkeyCreateContext;
    if (createContext == null || _loadingBool) {
      return;
    }

    setState(() {
      _loadingBool = true;
      _error = null;
    });

    try {
      String? origin = createContext.origin;
      if (origin == null || origin.isEmpty) {
        throw StateError('Passkey origin is missing');
      }

      PasskeyRegistrationContext registrationContext = PasskeyRegistrationContext(
        requestJson: createContext.requestJson,
        clientDataHash: createContext.clientDataHash,
        origin: origin,
        privilegedBool: createContext.privilegedBool,
      );

      PasskeyRegistrationResult result = await PasskeyRegistrationService().register(
        context: registrationContext,
        entryId: widget.entryId,
      );

      String responseJson = PasskeyRegistrationResponseBuilder.build(
        credentialId: result.credentialId,
        attestationObject: result.attestationObject,
        authenticatorData: result.authenticatorData,
        publicKey: result.publicKey,
      );

      await NativePasskeyCreate.finish(responseJson: responseJson);
    } catch (e) {
      debugPrint('Passkey creation failed: $e');

      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Failed to create passkey.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingBool = false;
        });
      }
    }
  }
}
