package edu.course.controller;

import edu.course.model.Course;
import edu.course.model.Student;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * 仅使用标准 Java 字符串拼装固定 JSON 结构，不引入 JSON 库。
 */
final class JsonResponse {

    private JsonResponse() {
    }

    static void write(HttpServletResponse response, int status, String json) throws IOException {
        response.setStatus(status);
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.getWriter().write(json);
    }

    static String success(String message, String dataJson) {
        return "{\"code\":\"SUCCESS\",\"message\":\"" + escape(message) + "\",\"data\":" + dataJson + "}";
    }

    static String error(String code, String message) {
        return "{\"code\":\"" + escape(code) + "\",\"message\":\"" + escape(message) + "\",\"data\":null}";
    }

    static String loginData(Student student) {
        return "{\"studentId\":\"" + escape(student.studentId()) + "\","
                + "\"studentName\":\"" + escape(student.studentName()) + "\"}";
    }

    static String coursesData(List<Course> courses) {
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < courses.size(); i++) {
            Course course = courses.get(i);
            if (i > 0) {
                json.append(',');
            }
            json.append("{\"courseId\":\"").append(escape(course.courseId()))
                    .append("\",\"courseName\":\"").append(escape(course.courseName()))
                    .append("\",\"teacherName\":\"").append(escape(course.teacherName()))
                    .append("\",\"credits\":").append(course.credits())
                    .append(",\"capacity\":").append(course.capacity())
                    .append(",\"remaining\":").append(course.remaining())
                    .append('}');
        }
        return json.append(']').toString();
    }

    private static String escape(String value) {
        if (value == null) {
            return "";
        }
        StringBuilder escaped = new StringBuilder(value.length() + 16);
        for (int i = 0; i < value.length(); i++) {
            char ch = value.charAt(i);
            switch (ch) {
                case '"' -> escaped.append("\\\"");
                case '\\' -> escaped.append("\\\\");
                case '\b' -> escaped.append("\\b");
                case '\f' -> escaped.append("\\f");
                case '\n' -> escaped.append("\\n");
                case '\r' -> escaped.append("\\r");
                case '\t' -> escaped.append("\\t");
                default -> {
                    if (ch < 0x20) {
                        escaped.append("\\u");
                        String hex = Integer.toHexString(ch);
                        for (int pad = hex.length(); pad < 4; pad++) {
                            escaped.append('0');
                        }
                        escaped.append(hex);
                    } else {
                        escaped.append(ch);
                    }
                }
            }
        }
        return escaped.toString();
    }
}
