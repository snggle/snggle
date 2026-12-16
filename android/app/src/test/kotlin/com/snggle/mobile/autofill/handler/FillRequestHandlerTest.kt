package com.snggle.mobile.autofill.handler

import android.os.CancellationSignal
import android.service.autofill.Dataset
import android.service.autofill.FillCallback
import android.service.autofill.FillContext
import android.service.autofill.FillRequest
import android.service.autofill.FillResponse
import android.view.autofill.AutofillId
import com.snggle.mobile.autofill.model.ParsedStructure
import com.snggle.mobile.autofill.parser.AssistStructureParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Test
import org.junit.runner.RunWith
import org.mockito.ArgumentCaptor
import org.mockito.Mockito.mock
import org.mockito.Mockito.verify
import org.mockito.Mockito.verifyNoInteractions
import org.mockito.Mockito.`when`
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class FillRequestHandlerTest {
    private val parser = mock(AssistStructureParser::class.java)
    private val handler = FillRequestHandler(RuntimeEnvironment.getApplication(), parser)
    private val request = mock(FillRequest::class.java)
    private val callback = mock(FillCallback::class.java)

    @Test
    fun `returns null response for empty fill contexts`() {
        `when`(request.fillContexts).thenReturn(emptyList())
        handler.handle(request, CancellationSignal(), callback)
        verify(callback).onSuccess(null)
        verifyNoInteractions(parser)
    }

    @Test
    fun `returns null response if no password field exists`() {
        val contexts = listOf(mock(FillContext::class.java))
        `when`(request.fillContexts).thenReturn(contexts)
        `when`(parser.parse(contexts)).thenReturn(ParsedStructure())
        handler.handle(request, CancellationSignal(), callback)
        verify(callback).onSuccess(null)
    }

    @Test
    fun `does not invoke callback when request was already canceled`() {
        val signal = CancellationSignal()
        signal.cancel()
        handler.handle(request, signal, callback)
        verifyNoInteractions(callback, parser)
    }

    @Test
    fun `returns non-null response when password field exists`() {
        assertNotNull(response(ParsedStructure(passwordId = mock(AutofillId::class.java), packageName = "com.example.app")))
    }

    @Test
    fun `includes both password ids in authenticated dataset`() {
        val usernameId = mock(AutofillId::class.java)
        val passwordId = mock(AutofillId::class.java)
        val confirmationId = mock(AutofillId::class.java)
        val dataset = datasets(response(ParsedStructure(
            usernameId = usernameId,
            passwordId = passwordId,
            packageName = "com.example.app",
            confirmPasswordId = confirmationId
        ))).single()
        assertEquals(listOf(usernameId, passwordId, confirmationId), fieldIds(dataset))
        assertNotNull(authentication(dataset))
    }

    @Test
    fun `omits confirmation from authenticated dataset when absent`() {
        val passwordId = mock(AutofillId::class.java)
        val dataset = datasets(response(ParsedStructure(passwordId = passwordId, packageName = "com.example.app"))).single()
        assertEquals(listOf(passwordId), fieldIds(dataset))
        assertNotNull(authentication(dataset))
    }

    private fun response(parsed: ParsedStructure): FillResponse {
        val contexts = listOf(mock(FillContext::class.java))
        `when`(request.fillContexts).thenReturn(contexts)
        `when`(parser.parse(contexts)).thenReturn(parsed)
        handler.handle(request, CancellationSignal(), callback)
        val captor = ArgumentCaptor.forClass(FillResponse::class.java)
        verify(callback).onSuccess(captor.capture())
        return requireNotNull(captor.value)
    }

    private fun authentication(dataset: Dataset): Any? {
        val method = Dataset::class.java.getDeclaredMethod("getAuthentication")
        method.isAccessible = true
        return method.invoke(dataset)
    }

    @Suppress("UNCHECKED_CAST")
    private fun datasets(response: FillResponse): List<Dataset> {
        val method = FillResponse::class.java.getDeclaredMethod("getDatasets")
        method.isAccessible = true
        return method.invoke(response) as List<Dataset>
    }

    @Suppress("UNCHECKED_CAST")
    private fun fieldIds(dataset: Dataset): List<AutofillId> {
        val field = Dataset::class.java.getDeclaredField("mFieldIds")
        field.isAccessible = true
        return field.get(dataset) as List<AutofillId>
    }
}
