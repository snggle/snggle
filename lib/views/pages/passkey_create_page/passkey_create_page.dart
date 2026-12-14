import 'dart:convert';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:snggle/config/locator.dart';
import 'package:snggle/infra/services/entries_service.dart';
import 'package:snggle/infra/services/passkey_registration_service.dart';
import 'package:snggle/shared/factories/entry_model_factory.dart';
import 'package:snggle/shared/models/entries/entry_model.dart';
import 'package:snggle/shared/models/passkeys/passkey_registration_context.dart';
import 'package:snggle/shared/models/passkeys/passkey_registration_result.dart';
import 'package:snggle/shared/native/passkey_create/native_passkey_create.dart';
import 'package:snggle/shared/native/passkey_create/passkey_create_context.dart';
import 'package:snggle/shared/utils/filesystem_path.dart';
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

  List<EntryModel> _entries = <EntryModel>[];
  int? _selectedEntryId;

  String? _error;

  bool _loadingBool = false;
  bool _entriesLoadingBool = true;
  bool _createNewEntryBool = false;

  bool get _entrySelectedBool => _selectedEntryId != null || _createNewEntryBool;

  bool get _createAvailableBool => !_loadingBool && !_entriesLoadingBool && _passkeyCreateContext != null && _error == null && _entrySelectedBool;

  @override
  void initState() {
    super.initState();
    _loadContext();
    _loadEntries();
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

  Future<void> _loadEntries() async {
    try {
      List<EntryModel> entries = await globalLocator<EntriesService>().getAllByParentPath(
        FilesystemPath.fromString('entries'),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _entries = entries;
        _entriesLoadingBool = false;
      });
    } catch (e) {
      debugPrint('Failed to load entries: $e');

      if (!mounted) {
        return;
      }

      setState(() {
        _entriesLoadingBool = false;
        _error = 'Failed to load entries.';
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
                        'Create a passkey to sign in securely without a password.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                      if (_error == null) ...<Widget>[
                        const SizedBox(height: 24),
                        if (_entriesLoadingBool)
                          const CircularProgressIndicator()
                        else
                          DropdownButton<int>(
                            value: _createNewEntryBool ? -1 : _selectedEntryId,
                            hint: const Text('Select entry'),
                            isExpanded: true,
                            items: <DropdownMenuItem<int>>[
                              ..._entries.map(
                                (EntryModel entry) => DropdownMenuItem<int>(
                                  value: entry.id,
                                  child: Text(
                                    entry.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const DropdownMenuItem<int>(
                                value: -1,
                                child: Text('+ Create new entry'),
                              ),
                            ],
                            onChanged: _loadingBool
                                ? null
                                : (int? value) {
                                    setState(() {
                                      _createNewEntryBool = value == -1;
                                      _selectedEntryId = value == -1 ? null : value;
                                    });
                                  },
                          ),
                      ],
                      if (_error != null) ...<Widget>[
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.red,
                          ),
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

    if (createContext == null || _loadingBool || !_entrySelectedBool) {
      return;
    }

    setState(() {
      _loadingBool = true;
      _error = null;
    });

    EntryModel? createdEntry;
    bool passkeyRegisteredBool = false;

    try {
      String? origin = createContext.origin;

      if (origin == null || origin.isEmpty) {
        throw StateError('Passkey origin is missing');
      }

      int entryId;

      if (_createNewEntryBool) {
        Map<String, dynamic> requestJson = jsonDecode(createContext.requestJson) as Map<String, dynamic>;

        Map<String, dynamic> rp = requestJson['rp'] as Map<String, dynamic>;

        String rpId = rp['id'] as String;
        String rpName = rp['name'] as String? ?? rpId;

        createdEntry = await globalLocator<EntryModelFactory>().createNewEntry(
          FilesystemPath.fromString('entries'),
          rpName,
          rpId,
          '',
          '',
          '',
        );

        entryId = createdEntry.id;
      } else {
        entryId = _selectedEntryId!;
      }

      PasskeyRegistrationContext registrationContext = PasskeyRegistrationContext(
        requestJson: createContext.requestJson,
        clientDataHash: createContext.clientDataHash,
        origin: origin,
        privilegedBool: createContext.privilegedBool,
      );

      PasskeyRegistrationResult result = await PasskeyRegistrationService().register(
        context: registrationContext,
        entryId: entryId,
      );

      passkeyRegisteredBool = true;

      String responseJson = PasskeyRegistrationResponseBuilder.build(
        credentialId: result.credentialId,
        attestationObject: result.attestationObject,
        authenticatorData: result.authenticatorData,
        publicKey: result.publicKey,
      );

      await NativePasskeyCreate.finish(
        responseJson: responseJson,
      );
    } catch (e) {
      debugPrint('Passkey creation failed: $e');

      if (!passkeyRegisteredBool && createdEntry != null) {
        try {
          await globalLocator<EntriesService>().deleteById(
            createdEntry.id,
          );
        } catch (cleanupError) {
          debugPrint('Failed to clean up entry: $cleanupError');
        }
      }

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
