// Build of the bulwark Gradle plugin. `./gradlew publishToMavenLocal` installs it locally;
// `./gradlew publish` (run by the release job) publishes it to GitHub Packages.
plugins {
    `java-gradle-plugin`
    `maven-publish`
}

group = "io.github.normalcrazy000"
// Kept equal in every stack by bulwark/tools/release.sh.
version = "0.1.0"

tasks.withType<JavaCompile>().configureEach {
    // Java 17 is the oldest JDK Gradle 9 runs on: the plugin works on any of them.
    options.release = 17
}

gradlePlugin {
    plugins {
        create("bulwark") {
            id = "io.github.normalcrazy000.bulwark"
            implementationClass = "io.github.normalcrazy000.bulwark.BulwarkPlugin"
        }
    }
}

publishing {
    repositories {
        maven {
            name = "GitHubPackages"
            url = uri("https://maven.pkg.github.com/NormalCrazy000/claudio_setup")
            // Credentials only from the environment, never from files.
            credentials {
                username = providers.environmentVariable("GITHUB_ACTOR").orNull
                password = providers.environmentVariable("GITHUB_TOKEN").orNull
            }
        }
    }
}
