package com.learny.service;

import com.learny.config.LessonProperties;
import com.learny.model.AllLessonsResponse;
import com.learny.model.LessonEntry;
import com.learny.model.SectorLessons;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Stream;

@Service
public class LessonService {

    private static final Pattern FILENAME_PATTERN = Pattern.compile("^(\\d+)-(\\d+)\\.txt$");
    private static final Pattern TYPE_MARKER_PATTERN =
            Pattern.compile("^#\\s*([WRC])$", Pattern.CASE_INSENSITIVE);
    private static final Pattern RULE_MARKER_PATTERN =
            Pattern.compile("(?m)^#RULE\\s*$", Pattern.CASE_INSENSITIVE);
    private static final Pattern TEST_MARKER_PATTERN =
            Pattern.compile("(?m)^#TEST\\s*$", Pattern.CASE_INSENSITIVE);

    private final Path lessonsDirectory;

    public LessonService(LessonProperties properties) {
        this.lessonsDirectory = Path.of(properties.directory()).toAbsolutePath().normalize();
    }

    public AllLessonsResponse getAllLessons() {
        if (!Files.isDirectory(lessonsDirectory)) {
            throw new ResponseStatusException(
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    "Lessons directory not found: " + lessonsDirectory
            );
        }

        Map<Integer, List<LessonEntry>> lessonsBySector = new HashMap<>();
        Map<Integer, Integer> maxLessonBySector = new HashMap<>();

        try (Stream<Path> files = Files.list(lessonsDirectory)) {
            files.filter(Files::isRegularFile)
                    .map(Path::getFileName)
                    .map(Path::toString)
                    .forEach(filename -> parseAndCollect(filename, lessonsBySector, maxLessonBySector));
        } catch (IOException e) {
            throw new ResponseStatusException(
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    "Failed to read lessons directory",
                    e
            );
        }

        List<SectorLessons> sectors = lessonsBySector.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(entry -> {
                    int sector = entry.getKey();
                    List<LessonEntry> lessons = entry.getValue().stream()
                            .sorted(Comparator.comparingInt(LessonEntry::lesson))
                            .toList();
                    return new SectorLessons(sector, maxLessonBySector.get(sector), lessons);
                })
                .toList();

        return new AllLessonsResponse(sectors);
    }

    private void parseAndCollect(
            String filename,
            Map<Integer, List<LessonEntry>> lessonsBySector,
            Map<Integer, Integer> maxLessonBySector
    ) {
        Matcher matcher = FILENAME_PATTERN.matcher(filename);
        if (!matcher.matches()) {
            return;
        }

        int sector = Integer.parseInt(matcher.group(1));
        int lesson = Integer.parseInt(matcher.group(2));
        Path file = lessonsDirectory.resolve(filename);

        try {
            String content = Files.readString(file, StandardCharsets.UTF_8);
            LessonEntry entry = parseLessonFile(lesson, content);
            lessonsBySector.computeIfAbsent(sector, ignored -> new ArrayList<>())
                    .add(entry);
            maxLessonBySector.merge(sector, lesson, Math::max);
        } catch (IOException e) {
            throw new ResponseStatusException(
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    "Failed to read lesson file: " + filename,
                    e
            );
        }
    }

    private LessonEntry parseLessonFile(int lesson, String content) {
        String normalized = content.replace("\r\n", "\n").replace('\r', '\n');
        int firstNewlineIndex = normalized.indexOf('\n');

        if (firstNewlineIndex < 0) {
            return new LessonEntry(lesson, normalized, "", "", "", List.of());
        }

        String header = normalized.substring(0, firstNewlineIndex);
        String afterHeader = normalized.substring(firstNewlineIndex + 1);
        String type = "";
        String remainder = afterHeader;

        int secondNewlineIndex = afterHeader.indexOf('\n');
        if (secondNewlineIndex < 0) {
            String mappedType = mapTypeMarker(afterHeader.trim());
            if (!mappedType.isEmpty()) {
                type = mappedType;
                remainder = "";
            }
        } else {
            String typeLine = afterHeader.substring(0, secondNewlineIndex).trim();
            String mappedType = mapTypeMarker(typeLine);
            if (!mappedType.isEmpty()) {
                type = mappedType;
                remainder = afterHeader.substring(secondNewlineIndex + 1);
            }
        }

        BodySections sections = parseBody(remainder);
        return new LessonEntry(lesson, header, type, sections.text(), sections.rule(), sections.test());
    }

    private BodySections parseBody(String remainder) {
        String working = remainder;
        String rule = "";

        Matcher ruleMatcher = RULE_MARKER_PATTERN.matcher(working);
        if (ruleMatcher.find()) {
            int blockStart = ruleMatcher.start();
            int contentStart = ruleMatcher.end();
            if (ruleMatcher.find()) {
                int contentEnd = ruleMatcher.start();
                int blockEnd = ruleMatcher.end();
                rule = working.substring(contentStart, contentEnd).strip();
                working = (working.substring(0, blockStart) + working.substring(blockEnd)).strip();
            }
        }

        Matcher testMatcher = TEST_MARKER_PATTERN.matcher(working);
        if (!testMatcher.find()) {
            return new BodySections(working.stripTrailing(), rule, List.of());
        }

        String text = working.substring(0, testMatcher.start()).stripTrailing();
        String testSection = working.substring(testMatcher.end()).stripLeading();
        List<String> testLines = testSection.lines()
                .map(String::trim)
                .filter(line -> !line.isEmpty())
                .toList();

        return new BodySections(text, rule, testLines);
    }

    private record BodySections(String text, String rule, List<String> test) {
    }

    private String mapTypeMarker(String typeLine) {
        Matcher matcher = TYPE_MARKER_PATTERN.matcher(typeLine);
        if (!matcher.matches()) {
            return "";
        }

        return switch (matcher.group(1).toUpperCase()) {
            case "W" -> "Words";
            case "R" -> "Reading";
            case "C" -> "Concept";
            default -> "";
        };
    }
}
