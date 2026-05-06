package com.example.btvvss9bt3;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet(name = "themeController", urlPatterns = {"/", "/change-theme"})
public class ThemeController extends HttpServlet {
    
    private static final String THEME_COOKIE_NAME = "theme";
    private static final int COOKIE_AGE_30_DAYS = 30 * 24 * 60 * 60; // 30 days in seconds
    private static final String DEFAULT_THEME = "light";
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Set security headers
        setSecurityHeaders(response);
        
        // Get theme from cookie safely
        String theme = getThemeFromRequest(request);
        
        // Add theme to model
        request.setAttribute("currentTheme", theme);
        
        // Forward to JSP
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Set security headers
        setSecurityHeaders(response);
        
        // Get theme parameter
        String theme = request.getParameter("theme");
        
        // Validate theme value
        if (!isValidTheme(theme)) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.setContentType("application/json");
            PrintWriter out = response.getWriter();
            out.println("{\"error\": \"Invalid theme value. Only 'light' or 'dark' are allowed.\"}");
            return;
        }
        
        // Create secure cookie with 30-day expiry
        createThemeCookie(response, theme);
        
        // Send success response
        response.setContentType("application/json");
        response.setStatus(HttpServletResponse.SC_OK);
        PrintWriter out = response.getWriter();
        out.println("{\"success\": true, \"theme\": \"" + escapeJson(theme) + "\"}");
    }
    
    /**
     * Safely extract theme from request cookies
     */
    private String getThemeFromRequest(HttpServletRequest request) {
        String theme = DEFAULT_THEME;
        
        if (request.getCookies() != null) {
            for (jakarta.servlet.http.Cookie cookie : request.getCookies()) {
                if (THEME_COOKIE_NAME.equals(cookie.getName())) {
                    String cookieValue = cookie.getValue();
                    if (isValidTheme(cookieValue)) {
                        theme = cookieValue;
                    }
                    break;
                }
            }
        }
        
        return theme;
    }
    
    /**
     * Validate theme value to prevent XSS
     */
    private boolean isValidTheme(String theme) {
        return theme != null && 
               (theme.equals("light") || theme.equals("dark")) &&
               theme.length() <= 10 &&
               theme.matches("^[a-z]+$");
    }
    
    /**
     * Create secure HttpOnly cookie for theme
     */
    private void createThemeCookie(HttpServletResponse response, String theme) {
        jakarta.servlet.http.Cookie themeCookie = new jakarta.servlet.http.Cookie(THEME_COOKIE_NAME, theme);
        
        // Set cookie properties for security
        themeCookie.setMaxAge(COOKIE_AGE_30_DAYS); // 30 days
        themeCookie.setPath("/"); // Available site-wide
        themeCookie.setHttpOnly(true); // Prevent JavaScript access
        themeCookie.setSecure(request.isSecure()); // Only send over HTTPS if available
        
        // Set SameSite policy (for modern browsers)
        String sameSiteValue = "Strict";
        response.setHeader("Set-Cookie", 
            String.format("%s=%s; Path=/; Max-Age=%d; HttpOnly; %s; SameSite=%s",
                themeCookie.getName(),
                themeCookie.getValue(),
                themeCookie.getMaxAge(),
                themeCookie.getSecure() ? "Secure" : "",
                sameSiteValue));
    }
    
    /**
     * Set security headers to prevent XSS attacks
     */
    private void setSecurityHeaders(HttpServletResponse response) {
        // Content Security Policy
        response.setHeader("Content-Security-Policy", 
            "default-src 'self'; " +
            "script-src 'self' 'unsafe-inline'; " +
            "style-src 'self' 'unsafe-inline'; " +
            "img-src 'self' data:; " +
            "font-src 'self'; " +
            "connect-src 'self'");
        
        // Additional security headers
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("X-Frame-Options", "DENY");
        response.setHeader("X-XSS-Protection", "1; mode=block");
        response.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
    }
    
    /**
     * Escape JSON output to prevent XSS
     */
    private String escapeJson(String input) {
        if (input == null) return "";
        return input.replace("\\", "\\\\")
                   .replace("\"", "\\\"")
                   .replace("\n", "\\n")
                   .replace("\r", "\\r")
                   .replace("\t", "\\t");
    }
}
