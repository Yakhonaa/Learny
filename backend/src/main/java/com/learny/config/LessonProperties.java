package com.learny.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "learny.lessons")
public record LessonProperties(String directory) {
}
