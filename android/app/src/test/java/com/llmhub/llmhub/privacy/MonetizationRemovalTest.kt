package com.llmhub.llmhub.privacy

import java.io.File
import org.junit.Assert.assertFalse
import org.junit.Test

class MonetizationRemovalTest {
    @Test
    fun androidPackagingDoesNotDeclareMonetizationSdkOrAdvertisingId() {
        val projectRoot = File(requireNotNull(System.getProperty("user.dir")))
        val appDirectory = sequenceOf(projectRoot, projectRoot.resolve("app"))
            .first { it.resolve("build.gradle.kts").isFile }

        val files = listOf(
            appDirectory.resolve("build.gradle.kts"),
            appDirectory.resolve("src/main/AndroidManifest.xml")
        )
        val prohibitedTokens = listOf(
            "play-services-ads",
            "user-messaging-platform",
            "billing-ktx",
            "ADMOB_",
            "DEBUG_PREMIUM",
            "com.google.android.gms.permission.AD_ID"
        )

        files.forEach { file ->
            val contents = file.readText()
            prohibitedTokens.forEach { token ->
                assertFalse("$token must not be declared in ${file.name}", contents.contains(token))
            }
        }
    }
}
