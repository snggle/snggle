package com.snggle.mobile.autofill.parser

import android.app.assist.AssistStructure
import android.service.autofill.FillContext
import android.view.autofill.AutofillId
import com.snggle.mobile.autofill.model.AutofillNodeMetadata
import com.snggle.mobile.autofill.model.FieldType
import com.snggle.mobile.autofill.model.ParsedStructure
import com.snggle.mobile.autofill.utils.FieldDetector

class AssistStructureParser(
    private val fieldDetector: FieldDetector = FieldDetector(),
) {

    fun parse(contexts: List<FillContext>): ParsedStructure {
        val merged = ParsedStructure()

        contexts.forEach { context ->
            val parsed = parseStructure(context.structure)
            merged.mergeWith(parsed)
        }

        if (merged.packageName == null) {
            merged.packageName = merged.detectedAppIdPackage
        }

        return merged
    }

    private fun parseStructure(structure: AssistStructure): ParsedStructure {
        val parsed = ParsedStructure(
            packageName = structure.activityComponent?.packageName
        )

        val state = ParseState(parsed)

        for (index in 0 until structure.windowNodeCount) {
            traverseNode(
                node = structure.getWindowNodeAt(index).rootViewNode,
                state = state
            )
        }

        state.resolveBestFieldPair()

        if (parsed.packageName == null) {
            parsed.packageName = parsed.detectedAppIdPackage
        }

        return parsed
    }

    private fun traverseNode(
        node: AssistStructure.ViewNode,
        state: ParseState,
        parentNodeIndex: Int? = null
    ) {
        val nodeIndex = state.nextNodeIndex()
        val metadata = AutofillNodeMetadata.from(node)

        updateDetectedPackageIfNeeded(state.parsed, metadata)

        node.autofillId?.let { autofillId ->
            collectFieldCandidate(
                node = node,
                metadata = metadata,
                autofillId = autofillId,
                nodeIndex = nodeIndex,
                state = state,
                parentNodeIndex = parentNodeIndex
            )
        }

        for (index in 0 until node.childCount) {
            traverseNode(
                node = node.getChildAt(index),
                state = state,
                parentNodeIndex = nodeIndex
            )
        }
    }

    private fun collectFieldCandidate(
        node: AssistStructure.ViewNode,
        metadata: AutofillNodeMetadata,
        autofillId: AutofillId,
        nodeIndex: Int,
        state: ParseState,
        parentNodeIndex: Int?
    ) {
        if (fieldDetector.isPasswordField(node, metadata)) {
            state.candidates.add(
                FieldCandidate(
                    id = autofillId,
                    type = CandidateType.PASSWORD,
                    usernameFieldType = null,
                    value = metadata.valueText,
                    index = nodeIndex,
                    focused = node.isFocused,
                    parentNodeIndex = parentNodeIndex,
                    confirmPasswordBool = fieldDetector.isConfirmPasswordField(metadata),
                    currentPasswordBool = fieldDetector.isCurrentPasswordField(metadata)
                )
            )

            return
        }

        if (fieldDetector.isUsernameField(node, metadata)) {
            val fieldType = fieldDetector.detectUsernameFieldType(metadata)

            state.candidates.add(
                FieldCandidate(
                    id = autofillId,
                    type = CandidateType.LOGIN,
                    usernameFieldType = fieldType,
                    value = metadata.valueText,
                    index = nodeIndex,
                    focused = node.isFocused,
                    parentNodeIndex = parentNodeIndex
                )
            )
        }
    }

    private fun resolveRegistrationPasswordPair(
        passwordCandidates: List<FieldCandidate>
    ): Pair<FieldCandidate, FieldCandidate>? {
        if (passwordCandidates.size != 2) {
            return null
        }

        if (passwordCandidates.any { it.currentPasswordBool }) {
            return null
        }

        val password = passwordCandidates
            .singleOrNull { !it.confirmPasswordBool }
            ?: return null

        val confirmation = passwordCandidates
            .singleOrNull { it.confirmPasswordBool }
            ?: return null

        if (password.parentNodeIndex == null ||
            password.parentNodeIndex != confirmation.parentNodeIndex
        ) {
            return null
        }

        if (password.index >= confirmation.index || password.id == confirmation.id) {
            return null
        }

        if (confirmation.value.isNotEmpty() &&
            confirmation.value != password.value
        ) {
            return null
        }

        return password to confirmation
    }

    private fun updateDetectedPackageIfNeeded(
        parsed: ParsedStructure,
        metadata: AutofillNodeMetadata
    ) {
        if (
            parsed.detectedAppIdPackage == null &&
            !metadata.idPackage.isNullOrBlank() &&
            metadata.idPackage != ANDROID_PACKAGE
        ) {
            parsed.detectedAppIdPackage = metadata.idPackage
        }
    }

    private fun ParseState.resolveBestFieldPair() {
        val loginCandidates = candidates
            .filter { it.type == CandidateType.LOGIN }
            .sortedBy { it.index }

        val passwordCandidates = candidates
            .filter { it.type == CandidateType.PASSWORD }
            .sortedBy { it.index }

        if (loginCandidates.isEmpty() && passwordCandidates.isEmpty()) return

        val focusedCandidate = candidates.firstOrNull { it.focused }

        val registrationPasswordPair = resolveRegistrationPasswordPair(passwordCandidates)
            ?.takeIf { (password, confirmation) ->
                when (focusedCandidate?.type) {
                    CandidateType.PASSWORD ->
                        focusedCandidate.id == password.id ||
                                focusedCandidate.id == confirmation.id

                    CandidateType.LOGIN ->
                        focusedCandidate.parentNodeIndex == password.parentNodeIndex &&
                                focusedCandidate.index < password.index

                    null -> false
                }
            }

        // For a registration pair, only associate an unambiguous login in its container.
        val selectedLogin = if (registrationPasswordPair != null) {
            val password = registrationPasswordPair.first
            if (focusedCandidate?.type == CandidateType.LOGIN) {
                focusedCandidate
            } else {
                loginCandidates.singleOrNull {
                    it.parentNodeIndex == password.parentNodeIndex && it.index < password.index
                }
            }
        } else {
            when (focusedCandidate?.type) {
                CandidateType.LOGIN -> focusedCandidate

                CandidateType.PASSWORD -> loginCandidates
                    .lastOrNull { it.index < focusedCandidate.index }
                    ?: loginCandidates.minByOrNull { kotlin.math.abs(it.index - focusedCandidate.index) }

                null -> loginCandidates.firstOrNull()
            }
        }

        val selectedPassword = registrationPasswordPair?.first
            ?: when (focusedCandidate?.type) {
                CandidateType.PASSWORD -> focusedCandidate

                CandidateType.LOGIN -> {
                    val nextLogin = loginCandidates.firstOrNull {
                        it.index > focusedCandidate.index
                    }

                    passwordCandidates.firstOrNull { password ->
                        password.index > focusedCandidate.index &&
                                (nextLogin == null || password.index < nextLogin.index)
                    } ?: passwordCandidates.minByOrNull {
                        kotlin.math.abs(it.index - focusedCandidate.index)
                    }
                }

                null -> passwordCandidates.firstOrNull()
            }

        selectedLogin?.let { login ->
            parsed.usernameId = login.id
            parsed.usernameFieldType = login.usernameFieldType ?: FieldType.UNKNOWN
            parsed.usernameValue = login.value
        }

        selectedPassword?.let { password ->
            parsed.passwordId = password.id
            parsed.passwordValue = password.value
            parsed.confirmPasswordId = registrationPasswordPair?.second?.id
        }
    }

    private fun ParsedStructure.mergeWith(other: ParsedStructure) {
        if (packageName == null) {
            packageName = other.packageName
        }

        if (other.usernameId != null || other.confirmPasswordId != null) {
            usernameId = other.usernameId
            usernameValue = other.usernameValue
            usernameFieldType = other.usernameFieldType
        }

        if (other.passwordId != null) {
            passwordId = other.passwordId
            passwordValue = other.passwordValue
            confirmPasswordId = other.confirmPasswordId
        } else {
            confirmPasswordId = null
        }

        if (detectedAppIdPackage == null) {
            detectedAppIdPackage = other.detectedAppIdPackage
        }
    }

    private class ParseState(val parsed: ParsedStructure) {
        val candidates = mutableListOf<FieldCandidate>()
        private var nodeIndex = 0

        fun nextNodeIndex(): Int {
            return nodeIndex++
        }
    }

    private data class FieldCandidate(
        val id: AutofillId,
        val type: CandidateType,
        val usernameFieldType: FieldType?,
        val value: String,
        val index: Int,
        val focused: Boolean,
        val parentNodeIndex: Int? = null,
        val confirmPasswordBool: Boolean = false,
        val currentPasswordBool: Boolean = false
    )

    private enum class CandidateType {
        LOGIN,
        PASSWORD
    }

    companion object {
        private const val ANDROID_PACKAGE = "android"
    }
}
