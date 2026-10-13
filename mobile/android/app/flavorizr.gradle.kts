import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("env")

    productFlavors {
        create("dev") {
            dimension = "env"
            applicationId = "com.bluty.app.dev"
            resValue(type = "string", name = "app_name", value = "Bluty Dev")
        }
        create("staging") {
            dimension = "env"
            applicationId = "com.bluty.app.staging"
            resValue(type = "string", name = "app_name", value = "Bluty Staging")
        }
        create("prod") {
            dimension = "env"
            applicationId = "com.bluty.app"
            resValue(type = "string", name = "app_name", value = "Bluty")
        }
    }

    buildFeatures.resValues = true
}