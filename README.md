# RikkeiMall Theme Switching Feature

## 📋 Mô tả dự án

Triển khai tính năng tùy chỉnh Giao diện Sáng/Tối (Light/Dark Mode) cho RikkeiMall với các yêu cầu:
- Persistent storage trong 30 ngày
- Bảo mật chống XSS attacks
- API endpoints an toàn
- Responsive UI với smooth transitions

## 🏗️ Kiến trúc giải pháp

### Phân tích công nghệ (Cookie vs Session)

**Lựa chọn: Cookie**
- ✅ Persistent storage qua nhiều phiên
- ✅ Tùy chỉnh thời hạn sống chính xác (30 ngày)
- ✅ Tự động gửi với mỗi request
- ✅ Không tiêu tốn tài nguyên server

**Không dùng Session:**
- ❌ Mất khi đóng trình duyệt
- ❌ Tiêu tốn tài nguyên server
- ❌ Timeout sau thời gian không hoạt động

### Bảo mật XSS

**Server-side protection:**
- HttpOnly cookies (ngăn JavaScript access)
- Secure flag (chỉ gửi qua HTTPS)
- SameSite policy (ngăn CSRF)
- Input validation và sanitization

**Client-side protection:**
- Content Security Policy headers
- Safe DOM manipulation (textContent thay vì innerHTML)
- Output encoding

## 📁 Cấu trúc project

```
src/
├── main/
│   ├── java/com/example/btvvss9bt3/
│   │   ├── ThemeController.java     # Main controller với APIs
│   │   └── HelloServlet.java        # Existing servlet
│   └── webapp/
│       ├── index.jsp                # Main UI với theme switching
│       └── test-theme.html          # Testing interface
├── build.gradle                    # Dependencies
├── theme-analysis-report.md         # Detailed analysis report
└── README.md                       # This file
```

## 🔧 Cài đặt và triển khai

### Yêu cầu
- Java 21+
- Servlet container (Tomcat 10+)
- Gradle 7+

### Dependencies
```gradle
dependencies {
    compileOnly('jakarta.servlet:jakarta.servlet-api:6.1.0')
    implementation('org.apache.commons:commons-text:1.12.0')
}
```

### Build và Deploy
```bash
# Build project
gradle build

# Deploy WAR file to Tomcat
# Copy build/libs/btvvss9bt3-1.0-SNAPSHOT.war to Tomcat webapps directory
```

## 🚀 API Endpoints

### 1. POST /change-theme
Thiết lập theme preference với 30-day cookie

**Request:**
```http
POST /change-theme
Content-Type: multipart/form-data

theme=dark|light
```

**Response:**
```json
// Success (200)
{
  "success": true,
  "theme": "dark"
}

// Error (400)
{
  "error": "Invalid theme value. Only 'light' or 'dark' are allowed."
}
```

**Security Headers:**
```
Set-Cookie: theme=dark; Path=/; Max-Age=2592000; HttpOnly; Secure; SameSite=Strict
Content-Security-Policy: default-src 'self'; script-src 'self' 'unsafe-inline'
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
X-XSS-Protection: 1; mode=block
```

### 2. GET /
Hiển thị trang chủ với theme được áp dụng

**Response:**
- HTML với `data-theme` attribute
- Theme được trích xuất an toàn từ cookie
- XSS-protected rendering

## 🧪 Testing

### Manual Testing
1. Truy cập `http://localhost:8080/btvvss9bt3/`
2. Click theme toggle button
3. Kiểm tra cookie trong browser dev tools
4. Refresh/đóng mở trình duyệt để test persistence

### Automated Testing
Mở `test-theme.html` để chạy comprehensive tests:
- API functionality
- Cookie security
- XSS protection
- Security headers validation

### Test Cases

| Test Case | Expected Result |
|-----------|-----------------|
| Valid theme change | ✅ Cookie set, theme applied |
| Invalid theme input | ❌ 400 Bad Request |
| XSS payload | ❌ Rejected with error |
| 30-day persistence | ✅ Theme remembered after browser restart |
| HttpOnly cookie | ✅ Not accessible via document.cookie |

## 🔒 Security Features

### Cookie Security
```java
// HttpOnly + Secure + SameSite
Set-Cookie: theme=dark; Path=/; Max-Age=2592000; HttpOnly; Secure; SameSite=Strict
```

### Input Validation
```java
private boolean isValidTheme(String theme) {
    return theme != null && 
           (theme.equals("light") || theme.equals("dark")) &&
           theme.length() <= 10 &&
           theme.matches("^[a-z]+$");
}
```

### XSS Prevention
- CSP headers
- Output encoding với StringEscapeUtils
- Safe DOM manipulation
- Content-Type validation

## 📊 Performance Considerations

- **Cookie size**: Minimal (~10 bytes)
- **Server load**: Negligible (simple string operations)
- **Client performance**: Fast CSS transitions
- **Network overhead**: One extra cookie per request

## 🐛 Troubleshooting

### Common Issues

1. **Theme not persisting**
   - Check browser cookie settings
   - Verify cookie expiry date
   - Ensure SameSite policy compatible

2. **XSS protection errors**
   - Verify CSP headers in response
   - Check for unsafe innerHTML usage
   - Validate input sanitization

3. **Theme not applying**
   - Check data-theme attribute in HTML
   - Verify CSS variables
   - Check JavaScript console for errors

### Debug Mode
Enable debug logging in `ThemeController.java`:
```java
// Add logging for troubleshooting
System.out.println("Theme request: " + theme);
System.out.println("Cookie validation: " + isValidTheme(theme));
```

## 📝 Implementation Notes

### Key Design Decisions
1. **HttpOnly cookies** for maximum security
2. **Server-side validation** as primary defense
3. **Graceful degradation** for JavaScript failures
4. **Progressive enhancement** with CSS transitions

### Future Enhancements
- Theme customization (colors, fonts)
- User preference synchronization
- A/B testing framework
- Analytics integration

## 📞 Hỗ trợ

For questions or issues:
1. Check `theme-analysis-report.md` for detailed analysis
2. Run `test-theme.html` for automated validation
3. Review browser console for JavaScript errors
4. Verify server logs for security events

---

**Version:** 1.0  
**Last Updated:** 2025  
**Security Level:** High (XSS Protected)
