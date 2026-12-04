(function () {
    'use strict';

    const statusBox = document.getElementById('status');
    const tablePanel = document.getElementById('tablePanel');
    const courseBody = document.getElementById('courseBody');
    const courseCount = document.getElementById('courseCount');

    function showStatus(text, isError) {
        statusBox.textContent = text;
        statusBox.classList.toggle('error', !!isError);
        statusBox.hidden = false;
    }

    function showTable(courses) {
        statusBox.hidden = true;
        tablePanel.hidden = false;
        courseCount.textContent = '共 ' + courses.length + ' 门可选课程';

        courses.forEach(function (course) {
            const row = document.createElement('tr');
            const values = [
                course.courseId,
                course.courseName,
                course.teacherName,
                course.credits,
                course.capacity,
                course.remaining
            ];
            values.forEach(function (value) {
                const cell = document.createElement('td');
                cell.textContent = value == null ? '' : String(value);
                row.appendChild(cell);
            });
            courseBody.appendChild(row);
        });
    }

    function redirectToLogin() {
        showStatus('登录已失效，请重新登录，正在返回登录页...', true);
        window.setTimeout(function () {
            window.location.replace('index.html');
        }, 1200);
    }

    async function loadCourses() {
        try {
            const response = await fetch('./api/courses', {
                method: 'GET',
                credentials: 'same-origin',
                cache: 'no-store'
            });

            if (response.status === 401) {
                redirectToLogin();
                return;
            }

            let result = null;
            try {
                result = await response.json();
            } catch (ignored) {
                result = null;
            }

            if (!response.ok || !result || result.code !== 'SUCCESS') {
                showStatus(result && result.code === 'INTERNAL_ERROR'
                    ? '服务器内部错误，请稍后重试'
                    : '课程加载失败，请稍后重试', true);
                return;
            }

            const courses = Array.isArray(result.data) ? result.data : [];
            if (courses.length === 0) {
                showStatus('暂无可选课程', false);
                return;
            }
            showTable(courses);
        } catch (error) {
            showStatus('网络异常，请检查服务是否启动', true);
        }
    }

    loadCourses();
})();
