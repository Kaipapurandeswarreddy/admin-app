package in.ambigo.admin;

import io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingService;
import com.google.firebase.messaging.RemoteMessage;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.provider.Settings;

public class MyFirebaseMessagingService extends FlutterFirebaseMessagingService {
    @Override
    public void onMessageReceived(RemoteMessage remoteMessage) {
        // Always call super to let the Flutter Dart side receive the message
        super.onMessageReceived(remoteMessage);
        
        // Stopped-vehicle emergency (5-min escalation) or legacy emergency
        // alert: show the system overlay alert even if the app is in
        // background or killed. High-priority FCM grants the background-start
        // exemption the overlay service needs.
        String type = remoteMessage.getData().get("type");
        if ("STOPPED_EMERGENCY".equals(type) || remoteMessage.getData().containsKey("emergency_alert")) {
            showEmergencyAlert(remoteMessage);
        }
    }

    private void showEmergencyAlert(RemoteMessage remoteMessage) {
        Context context = getApplicationContext();

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && Settings.canDrawOverlays(context)) {
            Intent overlayIntent = new Intent(context, EmergencyAlertOverlayService.class);
            for (String key : remoteMessage.getData().keySet()) {
                overlayIntent.putExtra(key, remoteMessage.getData().get(key));
            }
            context.startService(overlayIntent);
        }
    }
}
