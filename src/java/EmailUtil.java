
import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import java.util.Properties;

public class EmailUtil {

    public static void sendOtp(String recipientEmail, String otp)
            throws Exception {

        String senderEmail =
                System.getenv("TRAVEL_SMTP_EMAIL");

        String appPassword =
                System.getenv("TRAVEL_SMTP_APP_PASSWORD");

        // Check missing configuration
        if (senderEmail == null || senderEmail.trim().isEmpty()) {
            throw new Exception(
                "TRAVEL_SMTP_EMAIL is missing from Java environment."
            );
        }

        if (appPassword == null || appPassword.trim().isEmpty()) {
            throw new Exception(
                "TRAVEL_SMTP_APP_PASSWORD is missing from Java environment."
            );
        }

        senderEmail = senderEmail.trim();
        appPassword = appPassword.trim().replace(" ", "");

        Properties properties = new Properties();

        properties.put("mail.smtp.host", "smtp.gmail.com");
        properties.put("mail.smtp.port", "587");
        properties.put("mail.smtp.auth", "true");
        properties.put("mail.smtp.starttls.enable", "true");

        final String email = senderEmail;
        final String password = appPassword;

        Session mailSession = Session.getInstance(
            properties,
            new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(email, password);
                }
            }
        );

        Message message = new MimeMessage(mailSession);

        message.setFrom(new InternetAddress(email));

        message.setRecipients(
            Message.RecipientType.TO,
            InternetAddress.parse(recipientEmail)
        );

        message.setSubject(
            "Travel Management System - OTP Verification"
        );

        message.setText(
            "Dear User,\n\n"
            + "Your OTP for booking verification is: " + otp
            + "\n\nThis OTP is valid for 5 minutes."
            + "\nPlease do not share this OTP with anyone."
            + "\n\nThank you,\nTravel Management System"
        );

        Transport.send(message);
    }
}
