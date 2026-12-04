package edu.course.dao;

import edu.course.model.Course;
import edu.course.model.StudentAccount;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * 数据访问层。数据库连接配置统一来自进程环境变量：
 * COURSE_DB_URL / COURSE_DB_USER / COURSE_DB_PASSWORD。
 */
public class CourseDao {

    private final String url;
    private final String user;
    private final String password;

    public CourseDao() {
        this.url = System.getenv("COURSE_DB_URL");
        this.user = System.getenv("COURSE_DB_USER");
        this.password = System.getenv("COURSE_DB_PASSWORD");
    }

    /**
     * 按完整学号精确匹配（区分大小写）。参数为 null 或空字符串时返回 null。
     */
    public StudentAccount findStudentById(String studentId) {
        if (studentId == null || studentId.isEmpty()) {
            return null;
        }

        String sql = "SELECT student_id, student_name, password FROM students "
                + "WHERE BINARY student_id = BINARY ?";
        try (Connection connection = openConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, studentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return null;
                }
                return new StudentAccount(
                        resultSet.getString("student_id"),
                        resultSet.getString("student_name"),
                        resultSet.getString("password"));
            }
        } catch (SQLException e) {
            throw new IllegalStateException("数据库查询失败", e);
        }
    }

    /**
     * 返回全部课程（包括满员课程），按 courseId 升序；无数据时返回空 List。
     */
    public List<Course> findAllCourses() {
        String sql = "SELECT course_id, course_name, teacher_name, credits, capacity, remaining "
                + "FROM courses ORDER BY course_id ASC";
        List<Course> courses = new ArrayList<>();
        try (Connection connection = openConnection();
             Statement statement = connection.createStatement();
             ResultSet resultSet = statement.executeQuery(sql)) {
            while (resultSet.next()) {
                courses.add(new Course(
                        resultSet.getString("course_id"),
                        resultSet.getString("course_name"),
                        resultSet.getString("teacher_name"),
                        resultSet.getInt("credits"),
                        resultSet.getInt("capacity"),
                        resultSet.getInt("remaining")));
            }
            return courses;
        } catch (SQLException e) {
            throw new IllegalStateException("数据库查询失败", e);
        }
    }

    private Connection openConnection() throws SQLException {
        if (url == null || url.isBlank()) {
            throw new IllegalStateException("COURSE_DB_URL 未配置");
        }
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException("MySQL JDBC 驱动未加载", e);
        }
        return DriverManager.getConnection(url, user, password);
    }
}
