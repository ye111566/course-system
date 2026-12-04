(function () {
    'use strict';

    const form = document.getElementById('loginForm');
    const studentIdInput = document.getElementById('studentId');
    const passwordInput = document.getElementById('password');
    const message = document.getElementById('message');
    const loginButton = document.getElementById('loginButton');

    function showMessage(text) {
        message.textContent = text;
    }

    function isBlank(value) {
        return value == null || value.trim() === '';
    }

    function messageFor(code) {
        if (code === 'INVALID_PARAMETER') {
            return '学号和密码参数无效';
        }
        if (code === 'INVALID_CREDENTIALS') {
            return '学号或密码错误';
        }
        if (code === 'INTERNAL_ERROR') {
            return '服务器内部错误，请稍后重试';
        }
        return '登录失败，请稍后重试';
    }

    form.addEventListener('submit', async function (event) {
        event.preventDefault();
        showMessage('');

        const studentId = studentIdInput.value;
        const password = passwordInput.value;
        if (isBlank(studentId) || isBlank(password)) {
            showMessage('请输入学号和密码');
            return;
        }

        loginButton.disabled = true;
        loginButton.textContent = '登录中...';

        try {
            const response = await fetch('./api/login', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
                },
                body: new URLSearchParams({
                    studentId: studentId,
                    password: password
                }).toString(),
                credentials: 'same-origin',
                cache: 'no-store'
            });

            let result = null;
            try {
                result = await response.json();
            } catch (ignored) {
                result = null;
            }

            if (response.ok && result && result.code === 'SUCCESS') {
                window.location.replace('courses.html');
                return;
            }

            showMessage(result && result.code ? messageFor(result.code) : '登录失败，请稍后重试');
        } catch (error) {
            showMessage('网络异常，请检查服务是否启动');
        } finally {
            loginButton.disabled = false;
            loginButton.textContent = '登录';
        }
    });

    [studentIdInput, passwordInput].forEach(function (input) {
        input.addEventListener('input', function () {
            showMessage('');
        });
    });
})();
