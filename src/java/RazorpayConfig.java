

import com.razorpay.RazorpayClient;

public class RazorpayConfig {

    private static RazorpayClient razorpayClient;

    public static synchronized RazorpayClient getClient() throws Exception {

        if (razorpayClient == null) {

            String keyId = System.getenv("RAZORPAY_KEY_ID");
            String keySecret = System.getenv("RAZORPAY_KEY_SECRET");

            if (keyId == null || keyId.trim().isEmpty()) {
                throw new Exception(
                    "RAZORPAY_KEY_ID not found in Tomcat environment."
                );
            }

            if (keySecret == null || keySecret.trim().isEmpty()) {
                throw new Exception(
                    "RAZORPAY_KEY_SECRET not found in Tomcat environment."
                );
            }

            razorpayClient = new RazorpayClient(
                keyId.trim(),
                keySecret.trim()
            );
        }

        return razorpayClient;
    }

    public static String getKeyId() {

        String keyId = System.getenv("RAZORPAY_KEY_ID");

        if (keyId == null || keyId.trim().isEmpty()) {
            return null;
        }

        return keyId.trim();
    }

    public static String checkKeyStatus() {

        String keyId = System.getenv("RAZORPAY_KEY_ID");
        String keySecret = System.getenv("RAZORPAY_KEY_SECRET");

        return "Key ID: "
                + (keyId == null || keyId.trim().isEmpty()
                   ? "NOT FOUND" : "FOUND")
                + " | Secret: "
                + (keySecret == null || keySecret.trim().isEmpty()
                   ? "NOT FOUND" : "FOUND");
    }
}
