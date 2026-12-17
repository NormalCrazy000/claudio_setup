// Example project importing the bulwark plugin from Maven Local, where
// bulwark/tools/test.sh installs it. A real project takes it from GitHub Packages
// instead (see bulwark/README.md).
pluginManagement {
    repositories {
        mavenLocal()
        gradlePluginPortal()
    }
}

rootProject.name = "bulwark-example"
