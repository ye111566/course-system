package edu.course.controller;

import edu.course.dao.CourseDao;
import edu.course.model.Course;
import edu.course.service.CourseService;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/api/courses")
public class CourseServlet extends HttpServlet {

    private final CourseService courseService = new CourseService(new CourseDao());

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        Object studentId = session == null ? null : session.getAttribute("studentId");
        if (!(studentId instanceof String) || ((String) studentId).isBlank()) {
            JsonResponse.write(response, 401,
                    JsonResponse.error("UNAUTHORIZED", "请先登录"));
            return;
        }

        try {
            List<Course> courses = courseService.getAvailableCourses();
            JsonResponse.write(response, 200,
                    JsonResponse.success("查询成功", JsonResponse.coursesData(courses)));
        } catch (RuntimeException e) {
            log("课程查询失败", e);
            JsonResponse.write(response, 500,
                    JsonResponse.error("INTERNAL_ERROR", "服务器内部错误"));
        }
    }
}
