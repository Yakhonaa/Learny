package com.learny.service;

import com.learny.config.LessonProperties;
import com.learny.model.AllLessonsResponse;
import com.learny.model.LessonEntry;
import com.learny.model.SectorLessons;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;

class LessonServiceTest {

    @TempDir
    Path tempDir;

    private LessonService lessonService;

    @BeforeEach
    void setUp() throws IOException {
        Files.writeString(tempDir.resolve("1-1.txt"), "Lesson one header\nBody one");
        Files.writeString(tempDir.resolve("1-2.txt"), """
                Lesson two header
                Body two
                #TEST
                1.Behind-позаду
                2.Around-навколо
                """);
        Files.writeString(tempDir.resolve("1-4.txt"), "Lesson four header\nBody four");
        Files.writeString(tempDir.resolve("2-2.txt"), "Sector two header\nBody two");
        lessonService = new LessonService(new LessonProperties(tempDir.toString()));
    }

    @Test
    void getAllLessons_returnsAllSectorsWithMaxLessonCountPerSector() {
        AllLessonsResponse response = lessonService.getAllLessons();

        assertEquals(2, response.sectors().size());

        SectorLessons sectorOne = response.sectors().get(0);
        assertEquals(1, sectorOne.sector());
        assertEquals(4, sectorOne.lessonCount());
        assertEquals(
                List.of(
                        new LessonEntry(1, "Lesson one header", "Body one", List.of()),
                        new LessonEntry(2, "Lesson two header", "Body two", List.of(
                                "1.Behind-позаду",
                                "2.Around-навколо"
                        )),
                        new LessonEntry(4, "Lesson four header", "Body four", List.of())
                ),
                sectorOne.lessons()
        );

        SectorLessons sectorTwo = response.sectors().get(1);
        assertEquals(2, sectorTwo.sector());
        assertEquals(2, sectorTwo.lessonCount());
        assertEquals(
                List.of(new LessonEntry(2, "Sector two header", "Body two", List.of())),
                sectorTwo.lessons()
        );
    }
}
