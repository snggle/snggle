package com.snggle.mobile.autofill.handler

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.CancellationSignal
import android.service.autofill.Dataset
import android.service.autofill.FillCallback
import android.service.autofill.FillRequest
import android.service.autofill.FillResponse
import android.service.autofill.SaveInfo
import android.widget.RemoteViews
import com.snggle.mobile.R
import com.snggle.mobile.autofill.activity.AutofillAuthActivity
import com.snggle.mobile.autofill.model.FieldType
import com.snggle.mobile.autofill.model.ParsedStructure
import com.snggle.mobile.autofill.parser.AssistStructureParser
import com.snggle.mobile.common.FlutterConstants
import java.util.UUID

class FillRequestHandler(
    private val context: Context,
    private val structureParser: AssistStructureParser
) {

    fun handle(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
        callback: FillCallback
    ) {
        if (cancellationSignal.isCanceled) {
            return
        }

        if (request.fillContexts.isEmpty()) {
            callback.onSuccess(null)
            return
        }

        val parsed = structureParser.parse(request.fillContexts)

        if (parsed.passwordId == null) {
            callback.onSuccess(null)
            return
        }

        val response = buildFillResponse(parsed)

        callback.onSuccess(response)
    }

    private fun buildFillResponse(
        parsed: ParsedStructure
    ): FillResponse {
        return FillResponse.Builder()
            .apply {
                addAuthenticatedDataset(parsed)
                buildSaveInfo(parsed)?.let(::setSaveInfo)
            }
            .build()
    }

    private fun FillResponse.Builder.addAuthenticatedDataset(
        parsed: ParsedStructure
    ) {
        val usernameId = parsed.usernameId
        val passwordId = parsed.passwordId

        if (usernameId == null && passwordId == null) {
            return
        }

        val presentation = RemoteViews(
            context.packageName,
            R.layout.autofill_dataset_item
        ).apply {
            setTextViewText(
                android.R.id.text1,
                "Open Snggle"
            )
        }

        val authIntent = Intent(
            context,
            AutofillAuthActivity::class.java
        ).apply {
            data = Uri.Builder()
                .scheme("snggle")
                .authority("autofill-auth")
                .appendPath(UUID.randomUUID().toString())
                .build()

            putExtra(
                FlutterConstants.EXTRA_LAUNCH_ACTION,
                FlutterConstants.LAUNCH_ACTION_AUTOFILL
            )

            putExtra(
                AutofillAuthActivity.EXTRA_PACKAGE_NAME,
                parsed.packageName
            )

            usernameId?.let {
                putExtra(
                    AutofillAuthActivity.EXTRA_USERNAME_ID,
                    it
                )
            }

            passwordId?.let {
                putExtra(
                    AutofillAuthActivity.EXTRA_PASSWORD_ID,
                    it
                )
            }

            putExtra(
                AutofillAuthActivity.EXTRA_USERNAME_FIELD_TYPE,
                parsed.usernameFieldType?.name
                    ?: FieldType.UNKNOWN.name
            )
        }

        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            authIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or
                    PendingIntent.FLAG_IMMUTABLE
        )

        val dataset = Dataset.Builder()
            .setAuthentication(
                pendingIntent.intentSender
            )
            .apply {
                usernameId?.let {
                    setValue(
                        it,
                        null,
                        presentation
                    )
                }

                passwordId?.let {
                    setValue(
                        it,
                        null,
                        presentation
                    )
                }
            }
            .build()

        addDataset(dataset)
    }

    private fun buildSaveInfo(
        parsed: ParsedStructure
    ): SaveInfo? {
        val usernameId = parsed.usernameId
        val passwordId = parsed.passwordId ?: return null

        val saveDataType = if (usernameId != null) {
            SaveInfo.SAVE_DATA_TYPE_USERNAME or
                    SaveInfo.SAVE_DATA_TYPE_PASSWORD
        } else {
            SaveInfo.SAVE_DATA_TYPE_PASSWORD
        }

        return SaveInfo.Builder(
            saveDataType,
            arrayOf(passwordId)
        )
            .apply {
                usernameId?.let {
                    setOptionalIds(arrayOf(it))
                }

                setFlags(SaveInfo.FLAG_SAVE_ON_ALL_VIEWS_INVISIBLE)
            }
            .build()
    }
}