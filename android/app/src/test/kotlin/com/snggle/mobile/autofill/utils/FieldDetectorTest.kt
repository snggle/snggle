package com.snggle.mobile.autofill.utils

import android.app.assist.AssistStructure
import android.text.InputType
import android.view.View
import com.snggle.mobile.autofill.model.AutofillNodeMetadata
import com.snggle.mobile.autofill.model.FieldType
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.mockito.Mockito.mock
import org.mockito.Mockito.`when`
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class FieldDetectorTest {
    private lateinit var detector: FieldDetector
    private lateinit var node: AssistStructure.ViewNode

    @Before
    fun setUp() {
        detector = FieldDetector()
        node = mock(AssistStructure.ViewNode::class.java)

        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_TEXT)
    }

    @Test
    fun `recognizes password from autofill indicator`() {
        assertTrue(detector.isPasswordField(node, metadata(indicators = listOf("password"))))
    }

    @Test
    fun `recognizes text password input type`() {
        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_NONE)
        `when`(node.inputType).thenReturn(InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD)

        assertTrue(detector.isPasswordField(node, metadata()))
    }

    @Test
    fun `recognizes numeric password input type`() {
        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_NONE)
        `when`(node.inputType).thenReturn(InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD)

        assertTrue(detector.isPasswordField(node, metadata()))
    }

    @Test
    fun `does not treat regular text input as password`() {
        `when`(node.inputType).thenReturn(InputType.TYPE_CLASS_TEXT)
        assertFalse(detector.isPasswordField(node, metadata()))
    }

    @Test
    fun `recognizes username by indicator`() {
        assertTrue(detector.isUsernameField(node, metadata(indicators = listOf("username"))))
    }

    @Test
    fun `recognizes email by metadata`() {
        assertEquals(FieldType.EMAIL, detector.detectUsernameFieldType(metadata(indicators = listOf("emailaddress"))))
    }

    @Test
    fun `recognizes username rather than email when no email metadata exists`() {
        assertEquals(FieldType.USERNAME, detector.detectUsernameFieldType(metadata(indicators = listOf("username"))))
    }

    @Test
    fun `does not treat otp as password even with password indicator`() {
        assertFalse(detector.isPasswordField(node, metadata(indicators = listOf("smsotpcode", "password"))))
    }

    @Test
    fun `does not treat otp as username even with username indicator`() {
        assertFalse(detector.isUsernameField(node, metadata(indicators = listOf("smsotpcode", "username"))))
    }

    @Test
    fun `does not recognize search field as username merely because indicator exists`() {
        `when`(node.hint).thenReturn("Search")
        assertFalse(detector.isUsernameField(node, metadata(indicatorText = "search", idEntry = "search_field")))
    }

    @Test
    fun `does not treat a password as username`() {
        assertFalse(detector.isUsernameField(node, metadata(indicators = listOf("username", "password"))))
    }

    @Test
    fun `recognizes confirmation by resource id in different formats`() {
        listOf("confirmPassword", "confirm_password", "confirm-password", "password_confirmation", "repeat_password", "confirm_new_password").forEach {
            assertTrue(it, detector.isConfirmPasswordField(metadata(idEntry = it)))
        }
    }

    @Test
    fun `recognizes confirmation by indicator text`() {
        listOf("Confirm password", "Repeat password", "Powtórz hasło", "Potwierdź hasło").forEach {
            assertTrue(it, detector.isConfirmPasswordField(metadata(indicatorText = it)))
        }
    }

    @Test
    fun `recognizes confirmation by autofill indicator`() {
        assertTrue(detector.isConfirmPasswordField(metadata(indicators = listOf("confirmPassword"))))
    }

    @Test
    fun `does not recognize ambiguous password fields as confirmation`() {
        listOf("password", "password2", "confirm", "new_password", "current_password").forEach {
            assertFalse(it, detector.isConfirmPasswordField(metadata(idEntry = it)))
        }
    }

    @Test
    fun `recognizes current password role`() {
        listOf("current_password", "oldPassword", "Aktualne hasło", "Stare hasło").forEach {
            assertTrue(it, detector.isCurrentPasswordField(metadata(indicatorText = it)))
        }
    }

    @Test
    fun `does not treat new password or confirmation as current password`() {
        listOf("password", "new_password", "confirm_password", "confirm_new_password").forEach {
            assertFalse(it, detector.isCurrentPasswordField(metadata(idEntry = it)))
        }
    }

    @Test
    fun `does not recognize password container as password field`() {
        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_NONE)
        `when`(node.inputType).thenReturn(0)

        assertFalse(detector.isPasswordField(node, metadata(idEntry = "password_input_layout")))
    }

    @Test
    fun `does not recognize confirmation container as password field`() {
        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_NONE)
        `when`(node.inputType).thenReturn(0)

        assertFalse(detector.isPasswordField(node, metadata(idEntry = "password_repeat_input_layout")))
    }

    @Test
    fun `does not recognize password checkbox as password field`() {
        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_TOGGLE)

        assertFalse(detector.isPasswordField(node, metadata(idEntry = "password_checkbox")))
    }

    @Test
    fun `does not recognize password visibility button as password field`() {
        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_NONE)
        `when`(node.inputType).thenReturn(0)

        assertFalse(detector.isPasswordField(node, metadata(idEntry = "password_visibility_button")))
    }

    @Test
    fun `does not recognize username label as username field`() {
        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_NONE)
        `when`(node.inputType).thenReturn(0)

        assertFalse(detector.isUsernameField(node, metadata(idEntry = "username_label")))
    }

    @Test
    fun `recognizes username from text input type without autofill type`() {
        `when`(node.autofillType).thenReturn(View.AUTOFILL_TYPE_NONE)
        `when`(node.inputType).thenReturn(InputType.TYPE_CLASS_TEXT)

        assertTrue(detector.isUsernameField(node, metadata(indicators = listOf("username"))))
    }

    private fun metadata(
        indicators: List<String> = emptyList(),
        indicatorText: String = "",
        idEntry: String = ""
    ) = AutofillNodeMetadata(
        indicators = indicators.map { it.lowercase() },
        indicatorText = indicatorText.lowercase(),
        idEntry = idEntry.lowercase(),
        idPackage = null,
        valueText = ""
    )
}