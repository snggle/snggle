package com.snggle.mobile.autofill.model

data class ParsedSaveStructure(
    var packageName: String? = null,
    var webDomain: String? = null,
    var detectedAppIdPackage: String? = null,
    var emailValue: String? = null,
    var usernameValue: String? = null,
    var passwordValue: String? = null
)