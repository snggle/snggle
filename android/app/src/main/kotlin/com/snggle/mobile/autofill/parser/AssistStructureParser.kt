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
        ancestorNodeIndices: List<Int> = emptyList()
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
                ancestorNodeIndices = ancestorNodeIndices
            )
        }

        val childAncestorNodeIndices =
            ancestorNodeIndices + nodeIndex

        for (index in 0 until node.childCount) {
            traverseNode(
                node = node.getChildAt(index),
                state = state,
                ancestorNodeIndices = childAncestorNodeIndices
            )
        }
    }

    private fun collectFieldCandidate(
        node: AssistStructure.ViewNode,
        metadata: AutofillNodeMetadata,
        autofillId: AutofillId,
        nodeIndex: Int,
        state: ParseState,
        ancestorNodeIndices: List<Int>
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
                    ancestorNodeIndices = ancestorNodeIndices,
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
                    ancestorNodeIndices = ancestorNodeIndices,
                )
            )
        }
    }

    private fun findCommonAncestor(
        first: FieldCandidate,
        second: FieldCandidate
    ): Int? {
        return first.ancestorNodeIndices
            .lastOrNull { it in second.ancestorNodeIndices }
    }

    private fun resolveRegistrationPasswordPair(
        passwordCandidates: List<FieldCandidate>,
        focusedCandidate: FieldCandidate?
    ): Pair<FieldCandidate, FieldCandidate>? {
        if (focusedCandidate == null) {
            return null
        }

        val confirmation = passwordCandidates
            .singleOrNull { it.confirmPasswordBool }
            ?: return null

        val password = passwordCandidates
            .filter {
                !it.confirmPasswordBool &&
                        !it.currentPasswordBool &&
                        it.index < confirmation.index &&
                        it.id != confirmation.id
            }
            .mapNotNull { candidate ->
                val ancestor = findCommonAncestor(
                    candidate,
                    confirmation
                ) ?: return@mapNotNull null

                candidate to ancestor
            }
            .let { candidates ->
                val maxDepth = candidates.maxOfOrNull {
                    it.first.ancestorNodeIndices.indexOf(it.second)
                } ?: return null

                candidates.singleOrNull {
                    it.first.ancestorNodeIndices.indexOf(it.second) == maxDepth
                }?.first
            } ?: return null

        val commonAncestor = findCommonAncestor(
            password,
            confirmation
        ) ?: return null

        val relatedPasswordCandidates = passwordCandidates.filter {
            commonAncestor in it.ancestorNodeIndices
        }

        if (relatedPasswordCandidates.size != 2 ||
            relatedPasswordCandidates.any { it.currentPasswordBool }
        ) {
            return null
        }

        val focusedFieldMatches = when (focusedCandidate.type) {
            CandidateType.PASSWORD ->
                focusedCandidate.id == password.id ||
                        focusedCandidate.id == confirmation.id

            CandidateType.LOGIN ->
                commonAncestor in focusedCandidate.ancestorNodeIndices &&
                        focusedCandidate.index < password.index
        }

        if (!focusedFieldMatches) {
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

        val registrationPasswordPair =
            resolveRegistrationPasswordPair(
                passwordCandidates,
                focusedCandidate
            )

        // For a registration pair, only associate an unambiguous login in its container.
        val selectedLogin = if (registrationPasswordPair != null) {
            val (password, confirmation) = registrationPasswordPair

            val commonAncestor = findCommonAncestor(
                password,
                confirmation
            )

            loginCandidates.singleOrNull {
                commonAncestor in it.ancestorNodeIndices &&
                        it.index < password.index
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
        val ancestorNodeIndices: List<Int> = emptyList(),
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
