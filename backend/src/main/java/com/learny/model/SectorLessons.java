package com.learny.model;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.util.List;

public record SectorLessons(
        @JsonProperty("Sector") int sector,
        @JsonProperty("LessonCount") int lessonCount,
        @JsonProperty("Lessons") List<LessonEntry> lessons
) {
}
