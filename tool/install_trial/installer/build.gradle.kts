plugins {
    id("com.android.application")
}

// Two builds with different version codes are needed to try a self-update.
val trialVersion = (findProperty("trialVersion") as String? ?: "1").toInt()

android {
    namespace = "io.github.rmayobre.apporium.trial"
    compileSdk = 36

    defaultConfig {
        applicationId = "io.github.rmayobre.apporium.trial"
        minSdk = 26
        targetSdk = 36
        versionCode = trialVersion
        versionName = "$trialVersion"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}
