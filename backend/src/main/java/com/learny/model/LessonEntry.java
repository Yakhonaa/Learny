package com.learny.model;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.util.List;

public record LessonEntry(
        @JsonProperty("Lesson") int lesson,
        @JsonProperty("Header") String header,
        @JsonProperty("Type") String type,
        @JsonProperty("Text") String text,
        @JsonProperty("Rule") String rule,
        @JsonProperty("Test") List<String> test
) {
}
