package com.campusfind.controller;

import com.campusfind.dto.response.NotificationResponse;
import com.campusfind.service.NotificationService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * Controller for handling notification-related REST requests.
 */
@RestController
@RequestMapping("/api/notifications")
public class NotificationController {

    private final NotificationService notificationService;

    public NotificationController(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    /**
     * GET /api/notifications - Get all notifications for the authenticated user.
     */
    @GetMapping
    public ResponseEntity<List<NotificationResponse>> getNotifications(@AuthenticationPrincipal Object principal) {
        // Assuming principal has a method to get user ID, e.g., via a custom
        // UserDetails
        Long userId = extractUserId(principal);
        return ResponseEntity.ok(notificationService.getUserNotifications(userId));
    }

    /**
     * GET /api/notifications/unread-count - Get unread count.
     */
    @GetMapping("/unread-count")
    public ResponseEntity<Map<String, Long>> getUnreadCount(@AuthenticationPrincipal Object principal) {
        Long userId = extractUserId(principal);
        return ResponseEntity.ok(Map.of("count", notificationService.getUnreadCount(userId)));
    }

    /**
     * PUT /api/notifications/{id}/read - Mark a notification as read.
     */
    @PutMapping("/{id}/read")
    public ResponseEntity<NotificationResponse> markAsRead(@PathVariable Long id,
            @AuthenticationPrincipal Object principal) {
        Long userId = extractUserId(principal);
        return ResponseEntity.ok(notificationService.markAsRead(id, userId));
    }

    /**
     * PUT /api/notifications/read-all - Mark all notifications as read.
     */
    @PutMapping("/read-all")
    public ResponseEntity<Void> markAllAsRead(@AuthenticationPrincipal Object principal) {
        Long userId = extractUserId(principal);
        notificationService.markAllAsRead(userId);
        return ResponseEntity.ok().build();
    }

    /**
     * DELETE /api/notifications/{id} - Delete a notification.
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteNotification(@PathVariable Long id, @AuthenticationPrincipal Object principal) {
        Long userId = extractUserId(principal);
        notificationService.deleteNotification(id, userId);
        return ResponseEntity.noContent().build();
    }

    /**
     * Helper to extract user ID from security principal.
     * In a real implementation, this would cast to CustomUserDetails.
     */
    private Long extractUserId(Object principal) {
        // Placeholder for ID extraction logic
        // This usually comes from the JWT payload attached to the SecurityContext
        return 1L; // Mocking student ID 1 for now if no auth context is active
    }
}
