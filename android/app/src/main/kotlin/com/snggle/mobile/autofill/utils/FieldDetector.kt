package com.snggle.mobile.autofill.utils

import android.app.assist.AssistStructure
import android.text.InputType
import android.view.View
import androidx.autofill.HintConstants
import com.snggle.mobile.autofill.model.AutofillNodeMetadata
import com.snggle.mobile.autofill.model.FieldType

class FieldDetector {

    fun isPasswordField(
        node: AssistStructure.ViewNode,
        metadata: AutofillNodeMetadata
    ): Boolean {
        if (!node.looksLikeTextField() || isOtpField(metadata)) {
            return false
        }

        return metadata.containsAnyPasswordIndicator() ||
                isPasswordInputType(node.inputType)
    }

    fun isUsernameField(
        node: AssistStructure.ViewNode,
        metadata: AutofillNodeMetadata
    ): Boolean {
        if (!node.looksLikeTextField() ||
            isOtpField(metadata) ||
            isPasswordField(node, metadata)
        ) {
            return false
        }

        return metadata.containsAnyUsernameIndicator()
    }

    fun detectUsernameFieldType(metadata: AutofillNodeMetadata): FieldType {
        return if (metadata.containsAnyEmailIndicator()) {
            FieldType.EMAIL
        } else {
            FieldType.USERNAME
        }
    }

    private fun isOtpField(metadata: AutofillNodeMetadata): Boolean {
        return metadata.indicators.any { indicator ->
            OTP_INDICATOR_KEYWORDS.any { keyword -> indicator.contains(keyword) }
        } ||
                OTP_TEXT_KEYWORDS.any { keyword ->
                    metadata.indicatorText.contains(keyword) ||
                            metadata.idEntry.contains(keyword)
                }
    }

    fun isConfirmPasswordField(metadata: AutofillNodeMetadata): Boolean {
        return metadata.matchesPasswordRole(CONFIRM_PASSWORD_KEYWORDS)
    }

    fun isCurrentPasswordField(metadata: AutofillNodeMetadata): Boolean {
        return metadata.matchesPasswordRole(CURRENT_PASSWORD_KEYWORDS)
    }

    private fun AutofillNodeMetadata.matchesPasswordRole(
        keywords: Set<String>
    ): Boolean {
        return (indicators + indicatorText + idEntry).any { value ->
            val normalized = value.replace(Regex("[^\\p{L}\\p{N}]"), "")

            keywords.any { keyword -> normalized.contains(keyword) }
        }
    }

    private fun AutofillNodeMetadata.containsAnyPasswordIndicator(): Boolean {
        return indicators.any { indicator ->
            PASSWORD_INDICATOR_KEYWORDS.any { keyword -> indicator.contains(keyword) } ||
                    indicator == HintConstants.AUTOFILL_HINT_PASSWORD.lowercase()
        } ||
                PASSWORD_TEXT_KEYWORDS.any { keyword ->
                    indicatorText.contains(keyword) ||
                            idEntry.contains(keyword)
                }
    }

    private fun AutofillNodeMetadata.containsAnyUsernameIndicator(): Boolean {
        return indicators.any { indicator ->
            USERNAME_INDICATOR_KEYWORDS.any { keyword -> indicator.contains(keyword) } ||
                    indicator == HintConstants.AUTOFILL_HINT_USERNAME.lowercase() ||
                    indicator == HintConstants.AUTOFILL_HINT_EMAIL_ADDRESS.lowercase()
        } ||
                USERNAME_TEXT_KEYWORDS.any { keyword ->
                    indicatorText.contains(keyword) ||
                            idEntry.contains(keyword)
                }
    }

    private fun AutofillNodeMetadata.containsAnyEmailIndicator(): Boolean {
        return indicators.any { indicator ->
            EMAIL_KEYWORDS.any { keyword -> indicator.contains(keyword) }
        } ||
                EMAIL_KEYWORDS.any { keyword ->
                    indicatorText.contains(keyword) ||
                            idEntry.contains(keyword)
                }
    }

    private fun AssistStructure.ViewNode.looksLikeTextField(): Boolean {
        return autofillType == View.AUTOFILL_TYPE_TEXT ||
                (autofillType == View.AUTOFILL_TYPE_NONE &&
                        (isTextInputType(inputType) ||
                                isPasswordInputType(inputType)))
    }

    private fun isTextInputType(inputType: Int): Boolean {
        val inputClass = inputType and InputType.TYPE_MASK_CLASS
        return inputClass == InputType.TYPE_CLASS_TEXT
    }

    private fun isPasswordInputType(inputType: Int): Boolean {
        val inputClass = inputType and InputType.TYPE_MASK_CLASS
        val variation = inputType and InputType.TYPE_MASK_VARIATION

        return when (inputClass) {
            InputType.TYPE_CLASS_TEXT ->
                variation == InputType.TYPE_TEXT_VARIATION_PASSWORD ||
                        variation == InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD ||
                        variation == InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD

            InputType.TYPE_CLASS_NUMBER ->
                variation == InputType.TYPE_NUMBER_VARIATION_PASSWORD

            else -> false
        }
    }

    companion object {
        private val PASSWORD_INDICATOR_KEYWORDS = setOf("password")
        private val PASSWORD_TEXT_KEYWORDS = setOf(
            "password", "passcode", "hasło", "haslo", "pwd"
        )
        private val CONFIRM_PASSWORD_KEYWORDS = setOf(
            "confirmpassword", "passwordconfirm", "passwordconfirmation",
            "repeatpassword", "passwordrepeat", "retypepassword", "verifypassword",
            "confirmnewpassword", "repeatnewpassword", "powtórzhasło", "powtorzhaslo",
            "potwierdźhasło", "potwierdzhaslo"
        )
        private val CURRENT_PASSWORD_KEYWORDS = setOf(
            "currentpassword", "oldpassword", "aktualnehasło", "aktualnehaslo",
            "starehasło", "starehaslo"
        )
        private val USERNAME_INDICATOR_KEYWORDS = setOf("username", "email", "login")
        private val USERNAME_TEXT_KEYWORDS = setOf("email", "e-mail", "login", "username", "konto")
        private val EMAIL_KEYWORDS = setOf("email", "emailaddress", "e-mail", "mail")
        private val OTP_INDICATOR_KEYWORDS = setOf("otp", "smsotpcode", "one-time", "verification")
        private val OTP_TEXT_KEYWORDS = setOf(
            "authentication code", "verification code", "sms", "otp", "2fa",
            "kod uwierzytelniający", "verification"
        )
    }
}