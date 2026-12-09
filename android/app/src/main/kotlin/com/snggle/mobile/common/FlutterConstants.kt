package com.snggle.mobile.common

object FlutterConstants {
    // Routes
    const val MAIN_ROUTE = "/"
    const val AUTOFILL_ROUTE = "/autofill"
    const val AUTOFILL_SAVE_ROUTE = "/autofill-save"

    // Channels
    const val AUTOFILL_AUTH_CHANNEL = "snggle/autofill_auth"
    const val AUTOFILL_SAVE_CHANNEL = "snggle/autofill_save"
    const val APP_LAUNCH_CHANNEL = "snggle/app_launch"

    // App launch
    const val METHOD_GET_APP_LAUNCH_CONTEXT = "getAppLaunchContext"

    const val EXTRA_LAUNCH_ACTION = "launchAction"

    const val LAUNCH_ACTION_NONE = "none"
    const val LAUNCH_ACTION_AUTOFILL = "autofillAuth"
    const val LAUNCH_ACTION_AUTOFILL_SAVE = "autofillSave"

    // Autofill auth
    const val METHOD_GET_AUTOFILL_CONTEXT = "getAutofillContext"
    const val METHOD_SELECT_CREDENTIAL = "selectCredential"
    const val METHOD_CANCEL = "cancel"

    // Autofill save
    const val METHOD_GET_AUTOFILL_SAVE_CONTEXT = "getAutofillSaveContext"
    const val METHOD_FINISH_AUTOFILL_SAVE = "finishAutofillSave"
    const val METHOD_CANCEL_AUTOFILL_SAVE = "cancelAutofillSave"

    // Passkey create
    const val PASSKEY_CREATE_CHANNEL = "snggle/passkey_create"

    const val METHOD_GET_PASSKEY_CREATE_CONTEXT = "getPasskeyCreateContext"
    const val METHOD_FINISH_PASSKEY_CREATE = "finishPasskeyCreate"
    const val METHOD_CANCEL_PASSKEY_CREATE = "cancelPasskeyCreate"

    const val LAUNCH_ACTION_PASSKEY_CREATE = "passkeyCreate"
}