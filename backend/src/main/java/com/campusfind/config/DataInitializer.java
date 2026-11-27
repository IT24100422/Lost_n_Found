package com.campusfind.config;

import com.campusfind.model.Notification;
import com.campusfind.model.User;
import com.campusfind.model.enums.NotificationType;
import com.campusfind.repository.NotificationRepository;
import com.campusfind.repository.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.Optional;

@Configuration
public class DataInitializer {

    @Bean
    public CommandLineRunner initData(UserRepository userRepository, NotificationRepository notificationRepository) {
        return args -> {
            // 1. Create a test user if it doesn't exist
            String testUsername = "testuser";
            String testEmail = "test@example.com";

            User user;
            Optional<User> existingUser = userRepository.findByUsername(testUsername);
            if (existingUser.isEmpty()) {
                user = new User();
                user.setUsername(testUsername);
                user.setEmail(testEmail);
                user.setPassword("password123"); // In a real app, this would be encoded
                user = userRepository.save(user);
                System.out.println("Created test user: " + testUsername);
            } else {
                user = existingUser.get();
            }

            // 2. Clear existing notifications for a clean state in H2 (optional)
            // notificationRepository.deleteAll();

            // 3. Create sample notifications if none exist
            if (notificationRepository.countByUserIdAndReadFalse(user.getId()) == 0) {
                createNotification(user, NotificationType.MATCH_ALERT, "New Match Found!",
                        "A potential match for your lost 'Black Wallet' has been found near the Library.",
                        notificationRepository);

                createNotification(user, NotificationType.REMINDER, "Pickup Reminder",
                        "Please visit the security office to pick up your matched item.", notificationRepository);

                createNotification(user, NotificationType.SYSTEM_WARNING, "Security Update",
                        "The security office hours have been updated for the weekend.", notificationRepository);

                System.out.println("Seeded test notifications for user: " + testUsername);
            }
        };
    }

    private void createNotification(User user, NotificationType type, String title, String message,
            NotificationRepository repo) {
        Notification notification = new Notification();
        notification.setUser(user);
        notification.setType(type);
        notification.setTitle(title);
        notification.setMessage(message);
        notification.setRead(false);
        repo.save(notification);
    }
}
