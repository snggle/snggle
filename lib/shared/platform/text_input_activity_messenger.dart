import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class TextInputActivityMessenger extends ChangeNotifier implements BinaryMessenger {
  static const String _autofillMethod = 'TextInputClient.updateEditingStateWithTag';
  static const String _channelName = 'flutter/textinput';
  static const Set<String> _activityMethods = <String>{
    'TextInputClient.updateEditingState',
    'TextInputClient.updateEditingStateWithDeltas',
    'TextInputClient.performAction',
    'TextInputClient.performSelectors',
    'TextInputClient.updateFloatingCursor',
    _autofillMethod,
  };

  static const JSONMethodCodec _jsonMethodCodec = JSONMethodCodec();
  final BinaryMessenger _delegateBinaryMessenger;
  int? _clientId;

  TextInputActivityMessenger({required BinaryMessenger binaryMessenger}) : _delegateBinaryMessenger = binaryMessenger;

  @override
  Future<void> handlePlatformMessage(
    String channel,
    ByteData? messageByteData,
    ui.PlatformMessageResponseCallback? platformMessageResponseCallback,
  ) async {
    ui.channelBuffers.push(channel, messageByteData, (ByteData? responseByteData) => platformMessageResponseCallback?.call(responseByteData));
  }

  @override
  Future<ByteData?>? send(String channel, ByteData? messageByteData) {
    bool textInputChannelBool = channel == _channelName;
    if (textInputChannelBool) {
      _handleOutgoing(messageByteData);
    }
    return _delegateBinaryMessenger.send(channel, messageByteData);
  }

  @override
  void setMessageHandler(String channel, MessageHandler? messageHandler) {
    bool forwardedHandlerBool = channel != _channelName || messageHandler == null;
    if (forwardedHandlerBool) {
      _delegateBinaryMessenger.setMessageHandler(channel, messageHandler);
      return;
    }

    MessageHandler flutterMessageHandler = messageHandler;
    _delegateBinaryMessenger.setMessageHandler(channel, (ByteData? messageByteData) {
      _handleIncoming(messageByteData);
      return flutterMessageHandler(messageByteData);
    });
  }

  void _handleIncoming(ByteData? messageByteData) {
    MethodCall? methodCall = _decodeMessage(messageByteData);
    bool ignoredMessageBool = methodCall == null || _clientId == null;
    if (ignoredMessageBool) {
      return;
    }

    MethodCall decodedMethodCall = methodCall;
    if (_isAcceptedClient(decodedMethodCall) == false) {
      return;
    }
    bool connectionClosedBool = decodedMethodCall.method == 'TextInputClient.onConnectionClosed';
    if (connectionClosedBool) {
      _clientId = null;
      return;
    }
    bool userActivityBool = _activityMethods.contains(decodedMethodCall.method);
    if (userActivityBool) {
      notifyListeners();
    }
  }

  bool _isAcceptedClient(MethodCall methodCall) {
    Object? arguments = methodCall.arguments;
    if (arguments is! List<dynamic> || arguments.isEmpty) {
      return false;
    }
    bool autofillBool = methodCall.method == _autofillMethod;
    bool matchingClientBool = arguments.first == _clientId;
    bool debugClientBool = kDebugMode && arguments.first == -1;
    return autofillBool || matchingClientBool || debugClientBool;
  }

  void _handleOutgoing(ByteData? messageByteData) {
    MethodCall? methodCall = _decodeMessage(messageByteData);
    switch (methodCall?.method) {
      case 'TextInput.setClient':
        _clientId = switch (methodCall!.arguments) {
          [int clientId, ...] => clientId,
          _ => null,
        };
        break;
      case 'TextInput.clearClient':
        _clientId = null;
        break;
    }
  }

  MethodCall? _decodeMessage(ByteData? messageByteData) {
    bool messageMissingBool = messageByteData == null;
    if (messageMissingBool) {
      return null;
    }
    try {
      return _jsonMethodCodec.decodeMethodCall(messageByteData);
    } catch (_) {
      return null;
    }
  }
}
