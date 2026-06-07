package com.learny.controller;

import com.learny.model.AllLessonsResponse;
import com.learny.service.LessonService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/lessons")
public class LessonController {

    private final LessonService lessonService;

    public LessonController(LessonService lessonService) {
        this.lessonService = lessonService;
    }

    @GetMapping
    public AllLessonsResponse getAllLessons() {
        return lessonService.getAllLessons();
    }
}
