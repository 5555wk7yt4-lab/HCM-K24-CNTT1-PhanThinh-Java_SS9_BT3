# Báo cáo Phân tích và Thiết kế giải pháp Theme Light/Dark Mode

## Phần 1 - Báo cáo phân tích (I/O) và Thiết kế giải pháp

### 1. Xác định công cụ cần dùng (Cookie hay Session?)

#### **Lựa chọn: Cookie**

**Lý do chọn Cookie:**
- **Tính bền vững**: Cookie được lưu trữ trực tiếp trên máy client và tồn tại qua nhiều phiên làm việc, phù hợp với yêu cầu "nhớ thiết lập ít nhất 30 ngày"
- **Thời hạn sống tùy chỉnh**: Có thể thiết lập expiry date chính xác là 30 ngày (30 * 24 * 60 * 60 = 2,592,000 giây)
- **Tự động gửi**: Cookie tự động được gửi kèm với mỗi HTTP request đến server, giúp server dễ dàng trích xuất thông tin theme

**Tại sao không dùng Session:**
- **Session chết khi đóng trình duyệt**: Session chỉ tồn tại trong phiên làm việc hiện tại, mất khi người dùng tắt trình duyệt hoặc máy tính
- **Lưu trữ trên server**: Session tiêu tốn tài nguyên server để lưu trữ, không phù hợp cho dữ liệu đơn giản như theme preference
- **Timeout**: Session có thể timeout sau khoảng thời gian không hoạt động (thường 30 phút)

### 2. Chống bẫy dữ liệu XSS (Cross-Site Scripting)

#### **Vấn đề:**
Hacker có thể chèn mã độc `<script>` để truy cập `document.cookie` và đánh cắp/sửa đổi theme configuration.

#### **Giải pháp chống XSS:**

**A. Server-side protection:**
1. **HttpOnly Cookie**: Đặt cờ `HttpOnly=true` để ngăn JavaScript truy cập cookie qua `document.cookie`
2. **Secure Flag**: Đặt cờ `Secure=true` để chỉ gửi cookie qua HTTPS
3. **SameSite Policy**: Đặt `SameSite=Strict` hoặc `SameSite=Lax` để ngăn CSRF attacks

**B. Client-side validation:**
1. **Content Security Policy (CSP)**: Thiết lập CSP header để chặn script không đáng tin cậy
2. **Input Sanitization**: Validate và sanitize theme value trước khi lưu
3. **Output Encoding**: Encode dữ liệu khi hiển thị để ngăn XSS

**C. Implementation Strategy:**
- Sử dụng HttpOnly cookie để lưu theme preference
- Thêm CSP header: `Content-Security-Policy: default-src 'self'; script-src 'self' 'unsafe-inline'`
- Validate theme value chỉ cho phép "light" hoặc "dark"
- Sử dụng `setAttribute()` thay vì innerHTML để tránh XSS injection

### 3. Data Flow Design

**Theme Change Flow:**
1. Client gửi POST request đến `/change-theme` với theme value
2. Server validate theme value (light/dark)
3. Server set HttpOnly cookie với expiry 30 ngày
4. Server trả về success response

**Theme Load Flow:**
1. Client gửi GET request đến `/`
2. Server đọc theme cookie từ request
3. Server validate theme value
4. Server thêm theme attribute vào Model
5. JSP render với appropriate theme classes

### 4. Security Considerations

**Cookie Configuration:**
```
Set-Cookie: theme=dark; Path=/; Max-Age=2592000; HttpOnly; Secure; SameSite=Strict
```

**Validation Rules:**
- Theme value chỉ chấp nhận: "light", "dark"
- Length validation: max 10 characters
- Pattern matching:^[a-z]+$

**Response Headers:**
```
Content-Security-Policy: default-src 'self'; script-src 'self' 'unsafe-inline'
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
```

## Kết luận

Sử dụng Cookie với HttpOnly flag là giải pháp tối ưu cho việc lưu trữ theme preference với yêu cầu 30 ngày persistence. Kết hợp với các biện pháp bảo mật XSS, CSP và validation sẽ đảm bảo an toàn cho hệ thống.
