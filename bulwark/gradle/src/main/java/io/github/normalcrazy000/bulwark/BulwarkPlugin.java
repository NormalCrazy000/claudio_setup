package io.github.normalcrazy000.bulwark;

import org.gradle.api.Plugin;
import org.gradle.api.Project;

/**
 * The bulwark plugin: the shared standard of a Gradle project. For now it is a skeleton and
 * changes nothing; formatter and security checks will be added here.
 */
public class BulwarkPlugin implements Plugin<Project> {

  /**
   * Applies the bulwark standard to a project. Does nothing yet.
   *
   * @param project the project the plugin is applied to
   */
  @Override
  public void apply(Project project) {}
}
