<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="org.apache.commons.text.StringEscapeUtils" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>RikkeiMall - Theme Demo</title>
    <style>
        :root {
            --bg-primary: #ffffff;
            --bg-secondary: #f8f9fa;
            --text-primary: #212529;
            --text-secondary: #6c757d;
            --border-color: #dee2e6;
            --accent-color: #007bff;
        }
        
        [data-theme="dark"] {
            --bg-primary: #1a1a1a;
            --bg-secondary: #2d2d2d;
            --text-primary: #ffffff;
            --text-secondary: #b0b0b0;
            --border-color: #404040;
            --accent-color: #4dabf7;
        }
        
        body {
            margin: 0;
            padding: 0;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background-color: var(--bg-primary);
            color: var(--text-primary);
            transition: background-color 0.3s ease, color 0.3s ease;
            min-height: 100vh;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .header {
            background-color: var(--bg-secondary);
            padding: 20px 0;
            border-bottom: 1px solid var(--border-color);
            margin-bottom: 30px;
        }
        
        .theme-switcher {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 1000;
        }
        
        .theme-btn {
            background-color: var(--accent-color);
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 25px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s ease;
            box-shadow: 0 2px 5px rgba(0,0,0,0.2);
        }
        
        .theme-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.3);
        }
        
        .theme-btn:active {
            transform: translateY(0);
        }
        
        .content {
            background-color: var(--bg-secondary);
            padding: 30px;
            border-radius: 10px;
            border: 1px solid var(--border-color);
        }
        
        h1 {
            color: var(--text-primary);
            margin-bottom: 20px;
        }
        
        .feature-list {
            list-style: none;
            padding: 0;
        }
        
        .feature-list li {
            padding: 10px 0;
            border-bottom: 1px solid var(--border-color);
            color: var(--text-secondary);
        }
        
        .feature-list li:last-child {
            border-bottom: none;
        }
        
        .status {
            margin-top: 20px;
            padding: 15px;
            border-radius: 5px;
            font-weight: 500;
        }
        
        .status.success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        
        .status.error {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        
        [data-theme="dark"] .status.success {
            background-color: #1e4620;
            color: #b8d4c3;
            border: 1px solid #2d5f2f;
        }
        
        [data-theme="dark"] .status.error {
            background-color: #4a1e1e;
            color: #f8d7da;
            border: 1px solid #5f2d2d;
        }
        
        .loading {
            display: inline-block;
            width: 16px;
            height: 16px;
            border: 2px solid #f3f3f3;
            border-top: 2px solid var(--accent-color);
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin-left: 10px;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
    </style>
</head>
<body data-theme="<%= StringEscapeUtils.escapeHtml4((String) request.getAttribute("currentTheme")) %>">
    <div class="theme-switcher">
        <button class="theme-btn" onclick="toggleTheme()" id="themeToggleBtn">
            <span id="themeText">Loading...</span>
        </button>
    </div>
    
    <div class="header">
        <div class="container">
            <h1>RikkeiMall - Theme Switching Demo</h1>
        </div>
    </div>
    
    <div class="container">
        <div class="content">
            <h2>🎨 Tính năng Tùy chỉnh Giao diện Sáng/Tối</h2>
            <ul class="feature-list">
                <li>✅ Persistent storage với 30-day cookie</li>
                <li>✅ XSS protection với HttpOnly flag</li>
                <li>✅ Secure communication với SameSite policy</li>
                <li>✅ Content Security Policy headers</li>
                <li>✅ Input validation và sanitization</li>
                <li>✅ Smooth theme transitions</li>
            </ul>
            
            <div id="statusMessage"></div>
            
            <h3>Thông tin kỹ thuật:</h3>
            <ul class="feature-list">
                <li><strong>Current Theme:</strong> <span id="currentThemeDisplay"></span></li>
                <li><strong>Security:</strong> HttpOnly + Secure + SameSite cookies</li>
                <li><strong>Storage Duration:</strong> 30 days (2,592,000 seconds)</li>
                <li><strong>XSS Protection:</strong> CSP headers + input validation</li>
            </ul>
            
            <br/>
            <a href="hello-servlet" style="color: var(--accent-color);">Hello Servlet</a>
        </div>
    </div>

    <script>
        // Safe DOM manipulation - no innerHTML for user content
        function updateThemeDisplay(theme) {
            const themeText = document.getElementById('themeText');
            const currentThemeDisplay = document.getElementById('currentThemeDisplay');
            
            if (theme === 'dark') {
                themeText.textContent = '☀️ Light Mode';
                currentThemeDisplay.textContent = 'Dark Mode 🌙';
            } else {
                themeText.textContent = '🌙 Dark Mode';
                currentThemeDisplay.textContent = 'Light Mode ☀️';
            }
        }
        
        function showStatus(message, isError = false) {
            const statusDiv = document.getElementById('statusMessage');
            statusDiv.textContent = message; // Using textContent to prevent XSS
            statusDiv.className = 'status ' + (isError ? 'error' : 'success');
            
            // Auto-hide after 3 seconds
            setTimeout(() => {
                statusDiv.textContent = '';
                statusDiv.className = 'status';
            }, 3000);
        }
        
        function toggleTheme() {
            const btn = document.getElementById('themeToggleBtn');
            const currentTheme = document.body.getAttribute('data-theme');
            const newTheme = currentTheme === 'dark' ? 'light' : 'dark';
            
            // Show loading state
            const themeText = document.getElementById('themeText');
            const originalText = themeText.textContent;
            themeText.innerHTML = '<span class="loading"></span> Switching...';
            btn.disabled = true;
            
            // Create and send request safely
            const formData = new FormData();
            formData.append('theme', newTheme);
            
            fetch('change-theme', {
                method: 'POST',
                body: formData,
                credentials: 'same-origin' // Include cookies for security
            })
            .then(response => {
                if (!response.ok) {
                    throw new Error('Network response was not ok');
                }
                return response.json();
            })
            .then(data => {
                if (data.success) {
                    // Update theme attribute
                    document.body.setAttribute('data-theme', data.theme);
                    updateThemeDisplay(data.theme);
                    showStatus('Theme changed successfully! 🎉');
                } else {
                    throw new Error(data.error || 'Unknown error');
                }
            })
            .catch(error => {
                console.error('Error changing theme:', error);
                showStatus('Failed to change theme. Please try again.', true);
                // Restore original button text
                themeText.textContent = originalText;
            })
            .finally(() => {
                btn.disabled = false;
            });
        }
        
        // Initialize theme display on page load
        document.addEventListener('DOMContentLoaded', function() {
            const currentTheme = document.body.getAttribute('data-theme') || 'light';
            updateThemeDisplay(currentTheme);
        });
    </script>
</body>
</html>