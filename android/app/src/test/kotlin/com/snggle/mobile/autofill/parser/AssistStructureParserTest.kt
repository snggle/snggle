package com.snggle.mobile.autofill.parser

import android.app.assist.AssistStructure
import android.content.ComponentName
import android.service.autofill.FillContext
import android.view.View
import android.view.autofill.AutofillId
import android.view.autofill.AutofillValue
import com.snggle.mobile.autofill.model.FieldType
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.mockito.Mockito.mock
import org.mockito.Mockito.`when`
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class AssistStructureParserTest {
    private val parser = AssistStructureParser()

    @Test
    fun `selects username and password from a single form`() {
        val username = field("username", "alice", "username")
        val password = field("password", "  secret  ", "password")

        val result = parser.parse(listOf(context(username, password)))

        assertEquals(username.autofillId, result.usernameId)
        assertEquals(password.autofillId, result.passwordId)
        assertEquals("alice", result.usernameValue)
        assertEquals("  secret  ", result.passwordValue)
        assertEquals(FieldType.USERNAME, result.usernameFieldType)
        assertEquals("com.example.app", result.packageName)
        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `keeps login from older context when newer has only password`() {
        val username = field("username", "alice", "username")
        val password = field("password", "secret", "password")

        val result = parser.parse(listOf(context(username), context(password)))

        assertEquals(username.autofillId, result.usernameId)
        assertEquals("alice", result.usernameValue)
        assertEquals(password.autofillId, result.passwordId)
    }

    @Test
    fun `newer context replaces both login id and value including empty value`() {
        val oldLogin = field("username", "old-user", "username")
        val newLogin = field("username", "", "username")

        val result = parser.parse(listOf(context(oldLogin), context(newLogin)))

        assertEquals(newLogin.autofillId, result.usernameId)
        assertEquals("", result.usernameValue)
    }

    @Test
    fun `focused password prefers closest preceding username`() {
        val oldLogin = field("username", "first", "username")
        val recentLogin = field("username", "second", "username")
        val password = field("password", "secret", "password", focused = true)

        val result = parser.parse(
            listOf(context(oldLogin, recentLogin, password))
        )

        assertEquals(recentLogin.autofillId, result.usernameId)
        assertEquals(password.autofillId, result.passwordId)
    }

    @Test
    fun `returns null ids for a form without login fields`() {
        val result = parser.parse(
            listOf(context(field("search", "query", "search")))
        )

        assertNull(result.usernameId)
        assertNull(result.passwordId)
        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `selects registration pair when password is focused`() {
        assertRegistrationPair("password")
    }

    @Test
    fun `selects registration pair when confirmation is focused`() {
        assertRegistrationPair("confirmation")
    }

    @Test
    fun `selects registration pair when username is focused`() {
        assertRegistrationPair("username")
    }

    @Test
    fun `does not pair two ordinary password fields`() {
        val password = field("password", "", "password", true)
        val other = field("password", "", "password2")

        val result = parser.parse(listOf(context(password, other)))

        assertEquals(password.autofillId, result.passwordId)
        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `does not pair current password with confirmation`() {
        val current = field("password", "", "current_password", true)
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(listOf(context(current, confirmation)))

        assertEquals(current.autofillId, result.passwordId)
        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `does not pair passwords in a change password form`() {
        val current = field("password", "", "current_password")
        val password = field("newPassword", "", "new_password", true)
        val confirmation = field("newPassword", "", "confirm_new_password")

        val result = parser.parse(
            listOf(context(current, password, confirmation))
        )

        assertEquals(password.autofillId, result.passwordId)
        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `pairs passwords in different containers with common ancestor`() {
        val password = field("password", "", "password", true)
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(
            listOf(context(container(password), container(confirmation)))
        )

        assertEquals(password.autofillId, result.passwordId)
        assertEquals(confirmation.autofillId, result.confirmPasswordId)
    }

    @Test
    fun `pairs passwords in deeply nested containers`() {
        val password = field("password", "", "password", true)
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(
            listOf(
                context(
                    container(
                        container(container(password)),
                        container(confirmation)
                    )
                )
            )
        )

        assertEquals(password.autofillId, result.passwordId)
        assertEquals(confirmation.autofillId, result.confirmPasswordId)
    }

    @Test
    fun `does not pair passwords when unrelated login is focused`() {
        val login = field("username", "", "username", true)
        val password = field("password", "", "password")
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(
            listOf(context(container(login), container(password, confirmation)))
        )

        assertEquals(login.autofillId, result.usernameId)
        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `does not associate unrelated login with registration pair`() {
        val login = field("username", "", "username")
        val password = field("password", "", "password", true)
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(
            listOf(context(container(login), container(password, confirmation)))
        )

        assertNull(result.usernameId)
        assertEquals(password.autofillId, result.passwordId)
        assertEquals(confirmation.autofillId, result.confirmPasswordId)
    }

    @Test
    fun `does not pair passwords with differing nonempty confirmation`() {
        val password = field("password", "first", "password", true)
        val confirmation = field("password", "second", "confirm_password")

        val result = parser.parse(
            listOf(context(password, confirmation))
        )

        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `pairs passwords with matching nonempty confirmation`() {
        val password = field("password", "secret", "password", true)
        val confirmation = field("password", "secret", "confirm_password")

        val result = parser.parse(
            listOf(context(password, confirmation))
        )

        assertEquals(password.autofillId, result.passwordId)
        assertEquals(confirmation.autofillId, result.confirmPasswordId)
    }

    @Test
    fun `does not pair passwords without a focused candidate`() {
        val password = field("password", "", "password")
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(listOf(context(password, confirmation)))

        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `newer password context clears previous confirmation id`() {
        val password = field("password", "", "password", true)
        val confirmation = field("password", "", "confirm_password")
        val newPassword = field("password", "", "password", true)

        val result = parser.parse(
            listOf(context(password, confirmation), context(newPassword))
        )

        assertEquals(newPassword.autofillId, result.passwordId)
        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `newer context without passwords clears previous confirmation id`() {
        val password = field("password", "", "password", true)
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(
            listOf(
                context(password, confirmation),
                context(field("search", "", "search"))
            )
        )

        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `pairs passwords while ignoring unrelated password candidate`() {
        val password = field("passwordauto", "", "password_edit_text", true)
        val confirmation = field("passwordauto", "", "password_confirmation")
        val unrelated = field("passwordauto", "", "keyfile_name")

        val passwordContainer = container(
            container(container(password)),
            container(confirmation)
        )

        val unrelatedContainer = container(
            container(unrelated)
        )

        val result = parser.parse(
            listOf(context(passwordContainer, unrelatedContainer))
        )

        assertEquals(password.autofillId, result.passwordId)
        assertEquals(confirmation.autofillId, result.confirmPasswordId)
        assertNull(result.usernameId)
    }

    @Test
    fun `does not pair registration passwords when unrelated password is focused`() {
        val password = field("password", "", "password")
        val confirmation = field("password", "", "confirm_password")
        val unrelated = field("password", "", "other_password", true)

        val result = parser.parse(
            listOf(
                context(
                    container(password, confirmation),
                    container(unrelated)
                )
            )
        )

        assertEquals(unrelated.autofillId, result.passwordId)
        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `prefers password sharing the closest ancestor with confirmation`() {
        val unrelated = field("password", "", "other_password")
        val password = field("password", "", "password", true)
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(
            listOf(
                context(
                    container(unrelated),
                    container(
                        container(password),
                        container(confirmation)
                    )
                )
            )
        )

        assertEquals(password.autofillId, result.passwordId)
        assertEquals(confirmation.autofillId, result.confirmPasswordId)
    }

    @Test
    fun `does not pair passwords when multiple candidates share closest ancestor`() {
        val firstPassword = field("password", "", "password", true)
        val secondPassword = field("password", "", "another_password")
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(
            listOf(
                context(
                    firstPassword,
                    secondPassword,
                    confirmation
                )
            )
        )

        assertEquals(firstPassword.autofillId, result.passwordId)
        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `does not pair passwords with multiple confirmation candidates`() {
        val password = field("password", "", "password", true)
        val firstConfirmation = field("password", "", "confirm_password")
        val secondConfirmation = field("password", "", "repeat_password")

        val result = parser.parse(
            listOf(
                context(
                    password,
                    firstConfirmation,
                    secondConfirmation
                )
            )
        )

        assertNull(result.confirmPasswordId)
    }

    @Test
    fun `ignores noneditable password container`() {
        val password = field("password", "", "password", true)
        val confirmation = field("password", "", "confirm_password")

        val passwordContainer = container(password)
        val confirmationContainer = container(confirmation)

        `when`(passwordContainer.autofillId)
            .thenReturn(mock(AutofillId::class.java))
        `when`(passwordContainer.idEntry)
            .thenReturn("password_input_layout")
        `when`(passwordContainer.autofillType)
            .thenReturn(View.AUTOFILL_TYPE_NONE)

        `when`(confirmationContainer.autofillId)
            .thenReturn(mock(AutofillId::class.java))
        `when`(confirmationContainer.idEntry)
            .thenReturn("confirm_password_input_layout")
        `when`(confirmationContainer.autofillType)
            .thenReturn(View.AUTOFILL_TYPE_NONE)

        val result = parser.parse(
            listOf(context(passwordContainer, confirmationContainer))
        )

        assertEquals(password.autofillId, result.passwordId)
        assertEquals(confirmation.autofillId, result.confirmPasswordId)
    }

    @Test
    fun `does not pair passwords from different windows`() {
        val password = field("password", "", "password", true)
        val confirmation = field("password", "", "confirm_password")

        val result = parser.parse(
            listOf(
                multiWindowContext(
                    container(password),
                    container(confirmation)
                )
            )
        )

        assertEquals(password.autofillId, result.passwordId)
        assertNull(result.confirmPasswordId)
    }

    private fun assertRegistrationPair(focusedField: String) {
        val username = field("email", "", "email", focusedField == "username")
        val password = field("password", "", "password", focusedField == "password")
        val confirmation = field("password", "", "confirm_password", focusedField == "confirmation")

        val result = parser.parse(
            listOf(context(username, password, confirmation))
        )

        assertEquals(username.autofillId, result.usernameId)
        assertEquals(FieldType.EMAIL, result.usernameFieldType)
        assertEquals(password.autofillId, result.passwordId)
        assertEquals(confirmation.autofillId, result.confirmPasswordId)
    }

    private fun field(
        indicator: String,
        value: String,
        idEntry: String,
        focused: Boolean = false
    ): AssistStructure.ViewNode {
        val node = mock(AssistStructure.ViewNode::class.java)
        val autofillId = mock(AutofillId::class.java)

        `when`(node.autofillId).thenReturn(autofillId)
        `when`(node.autofillHints).thenReturn(arrayOf(indicator))
        `when`(node.autofillValue).thenReturn(AutofillValue.forText(value))
        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_TEXT)
        `when`(node.idEntry).thenReturn(idEntry)
        `when`(node.idPackage).thenReturn("com.example.app")
        `when`(node.isFocused).thenReturn(focused)

        return node
    }

    private fun container(
        vararg fields: AssistStructure.ViewNode
    ): AssistStructure.ViewNode {
        val root = mock(AssistStructure.ViewNode::class.java)

        `when`(root.childCount).thenReturn(fields.size)

        fields.forEachIndexed { index, field ->
            `when`(root.getChildAt(index)).thenReturn(field)
        }

        return root
    }

    private fun context(
        vararg fields: AssistStructure.ViewNode
    ): FillContext {
        return multiWindowContext(container(*fields))
    }

    private fun multiWindowContext(
        vararg roots: AssistStructure.ViewNode
    ): FillContext {
        val structure = mock(AssistStructure::class.java)

        `when`(structure.activityComponent).thenReturn(
            ComponentName(
                "com.example.app",
                "com.example.app.LoginActivity"
            )
        )

        `when`(structure.windowNodeCount).thenReturn(roots.size)

        roots.forEachIndexed { index, root ->
            val window = mock(AssistStructure.WindowNode::class.java)

            `when`(window.rootViewNode).thenReturn(root)
            `when`(structure.getWindowNodeAt(index)).thenReturn(window)
        }

        val context = mock(FillContext::class.java)
        `when`(context.structure).thenReturn(structure)

        return context
    }
}