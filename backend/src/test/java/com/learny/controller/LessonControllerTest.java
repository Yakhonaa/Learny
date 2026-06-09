package com.learny.controller;

import com.learny.model.AllLessonsResponse;
import com.learny.model.LessonEntry;
import com.learny.model.SectorLessons;
import com.learny.service.LessonService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.util.List;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(LessonController.class)
class LessonControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private LessonService lessonService;

    @Test
    void getAllLessons_returnsJsonWithExpectedFieldNames() throws Exception {
        when(lessonService.getAllLessons()).thenReturn(new AllLessonsResponse(List.of(
                new SectorLessons(1, 4, List.of(
                        new LessonEntry(1, "First header", "Reading", "First body", "", List.of()),
                        new LessonEntry(2, "Second header", "Words", "Second body", "Rule body", List.of(
                                "1.Behind-позаду"
                        ))
                ))
        )));

        mockMvc.perform(get("/api/lessons"))
                .andExpect(status().isOk())
                .andExpect(content().contentType(MediaType.APPLICATION_JSON))
                .andExpect(content().json("""
                        {
                          "Sectors": [
                            {
                              "Sector": 1,
                              "LessonCount": 4,
                              "Lessons": [
                                {
                                  "Lesson": 1,
                                  "Header": "First header",
                                  "Type": "Reading",
                                  "Text": "First body",
                                  "Rule": "",
                                  "Test": []
                                },
                                {
                                  "Lesson": 2,
                                  "Header": "Second header",
                                  "Type": "Words",
                                  "Text": "Second body",
                                  "Rule": "Rule body",
                                  "Test": ["1.Behind-позаду"]
                                }
                              ]
                            }
                          ]
                        }
                        """));
    }
}
