package com.campusfind.service;

import com.campusfind.dto.response.NotificationResponse;
import com.campusfind.exception.ResourceNotFoundException;
import com.campusfind.model.Notification;
import com.campusfind.model.User;
import com.campusfind.model.enums.NotificationType;
import com.campusfind.repository.NotificationRepository;
import com.campusfind.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

/**
 * Service for managing user notifications and alerts.
 */
@Service
public class NotificationService {

    private final NotificationRepository notificationRepository;
    private final UserRepository userRepository;

    public NotificationService(NotificationRepository notificationRepository, UserRepository userRepository) {
        this.notificationRepository = notificationRepository;
        this.userRepository = userRepository;
    }

    /**
     * Retrieves all notifications for a specific user.
     *
     * @param userId the user's ID
     * @return list of notification response DTOs
     */
    @Transactional(readOnly = true)
    public List<NotificationResponse> getUserNotifications(Long userId) {
        return notificationRepository.findByUserIdOrderByCreatedAtDesc(userId)
                .stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    /**
     * Gets the count of unread notifications for a user.
     *
     * @param userId the user's ID
     * @return count of unread notifications
     */
    @Transactional(readOnly = true)
    public long getUnreadCount(Long userId) {
        return notificationRepository.countByUserIdAndReadFalse(userId);
    }

    /**
     * Marks a specific notification as read.
     *
     * @param notificationId the notification's ID
     * @param userId         the authenticated user's ID
     * @return the updated notification response
     */
    @Transactional
    public NotificationResponse markAsRead(Long notificationId, Long userId) {
        Notification notification = notificationRepository.findById(notificationId)
                .orElseThrow(() -> new ResourceNotFoundException("Notification not found with id: " + notificationId));

        if (!notification.getUser().getId().equals(userId)) {
            throw new RuntimeException("Unauthorized to access this notification");
        }

        notification.setRead(true);
        return mapToResponse(notificationRepository.save(notification));
    }

    /**
     * Marks all notifications for a user as read.
     *
     * @param userId the user's ID
     */
    @Transactional
    public void markAllAsRead(Long userId) {
        List<Notification> unread = notificationRepository.findByUserIdOrderByCreatedAtDesc(userId)
                .stream()
                .filter(n -> !n.isRead())
                .peek(n -> n.setRead(true))
                .toList();
        notificationRepository.saveAll(unread);
    }

    /**
     * Deletes a specific notification.
     *
     * @param notificationId the notification's ID
     * @param userId         the authenticated user's ID
     */
    @Transactional
    public void deleteNotification(Long notificationId, Long userId) {
        Notification notification = notificationRepository.findById(notificationId)
                .orElseThrow(() -> new ResourceNotFoundException("Notification not found with id: " + notificationId));

        if (!notification.getUser().getId().equals(userId)) {
            throw new RuntimeException("Unauthorized to delete this notification");
        }

        notificationRepository.delete(notification);
    }

    /**
     * Internal helper to create a new notification.
     */
    @Transactional
    public void createNotification(Long userId, NotificationType type, String title, String message, Long matchId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + userId));

        Notification notification = new Notification();
        notification.setUser(user);
        notification.setType(type);
        notification.setTitle(title);
        notification.setMessage(message);
        notification.setRead(false);

        // Match mapping logic would go here if Match repository was available
        // For now, we follow the simplified architecture

        notificationRepository.save(notification);
    }

    private NotificationResponse mapToResponse(Notification notification) {
        return NotificationResponse.builder()
                .id(notification.getId())
                .type(notification.getType())
                .title(notification.getTitle())
                .message(notification.getMessage())
                .read(notification.isRead())
                .matchId(notification.getMatch() != null ? notification.getMatch().getId() : null)
                .createdAt(notification.getCreatedAt())
                .build();
    }
}
