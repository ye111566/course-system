package edu.course.service;

import edu.course.dao.CourseDao;
import edu.course.model.Course;
import edu.course.model.Student;
import edu.course.model.StudentAccount;

import java.util.ArrayList;
import java.util.List;

public class CourseService {

    private final CourseDao courseDao;

    public CourseService(CourseDao courseDao) {
        if (courseDao == null) {
            throw new IllegalArgumentException("courseDao 不能为 null");
        }
        this.courseDao = courseDao;
    }

    /**
     * 校验学号与密码。参数为 null 或空白时返回 null；认证失败返回 null。
     */
    public Student login(String studentId, String password) {
        if (studentId == null || studentId.trim().isEmpty()
                || password == null || password.trim().isEmpty()) {
            return null;
        }

        StudentAccount account = courseDao.findStudentById(studentId);
        if (account == null) {
            return null;
        }
        if (!account.password().equals(password)) {
            return null;
        }
        return new Student(account.studentId(), account.studentName());
    }

    /**
     * 仅保留 remaining &gt; 0 的课程，保持 courseId 升序。
     */
    public List<Course> getAvailableCourses() {
        List<Course> available = new ArrayList<>();
        for (Course course : courseDao.findAllCourses()) {
            if (course.remaining() > 0) {
                available.add(course);
            }
        }
        return available;
    }
}
