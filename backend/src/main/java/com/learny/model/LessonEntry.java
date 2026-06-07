package com.learny.model;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.util.List;

public record LessonEntry(
        @JsonProperty("Lesson") int lesson,
        @JsonProperty("Header") String header,
        @JsonProperty("Text") String text,
        @JsonProperty("Test") List<String> test
) {
}
