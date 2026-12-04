package edu.course.controller;

import edu.course.dao.CourseDao;
import edu.course.model.Student;
import edu.course.service.CourseService;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Locale;

@WebServlet("/api/login")
public class LoginServlet extends HttpServlet {

    private final CourseService courseService = new CourseService(new CourseDao());

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        request.setCharacterEncoding("UTF-8");

        try {
            if (request.getQueryString() != null) {
                reject(request, response, 400, "INVALID_PARAMETER", "学号和密码参数无效");
                return;
            }

            String contentType = request.getContentType();
            String mediaType = contentType == null ? "" : contentType.split(";", 2)[0].trim();
            if (!"application/x-www-form-urlencoded".equals(mediaType.toLowerCase(Locale.ROOT))) {
                reject(request, response, 400, "INVALID_PARAMETER", "学号和密码参数无效");
                return;
            }

            String[] studentIds = request.getParameterValues("studentId");
            String[] passwords = request.getParameterValues("password");
            if (studentIds == null || passwords == null
                    || studentIds.length != 1 || passwords.length != 1
                    || isBlank(studentIds[0]) || isBlank(passwords[0])) {
                reject(request, response, 400, "INVALID_PARAMETER", "学号和密码参数无效");
                return;
            }

            Student student = courseService.login(studentIds[0], passwords[0]);
            if (student == null) {
                reject(request, response, 401, "INVALID_CREDENTIALS", "学号或密码错误");
                return;
            }

            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession session = request.getSession(true);
            session.setMaxInactiveInterval(1800);
            session.setAttribute("studentId", student.studentId());

            JsonResponse.write(response, 200,
                    JsonResponse.success("登录成功", JsonResponse.loginData(student)));
        } catch (RuntimeException e) {
            invalidateSession(request);
            log("登录处理失败", e);
            JsonResponse.write(response, 500, JsonResponse.error("INTERNAL_ERROR", "服务器内部错误"));
        }
    }

    private void reject(HttpServletRequest request, HttpServletResponse response,
                        int status, String code, String message) throws IOException {
        invalidateSession(request);
        JsonResponse.write(response, status, JsonResponse.error(code, message));
    }

    private void invalidateSession(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
