package com.learny.model;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.util.List;

public record AllLessonsResponse(
        @JsonProperty("Sectors") List<SectorLessons> sectors
) {
}
