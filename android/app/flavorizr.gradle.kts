import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("flavor-type")

    productFlavors {
        create("dev") {
            dimension = "flavor-type"
            applicationId = "com.carllix.flutter_starter_kit.dev"
            resValue(type = "string", name = "app_name", value = "Starter Kit Dev")
        }
        create("staging") {
            dimension = "flavor-type"
            applicationId = "com.carllix.flutter_starter_kit.staging"
            resValue(type = "string", name = "app_name", value = "Starter Kit Staging")
        }
        create("production") {
            dimension = "flavor-type"
            applicationId = "com.carllix.flutter_starter_kit"
            resValue(type = "string", name = "app_name", value = "Starter Kit")
        }
    }

    buildFeatures.resValues = true
}