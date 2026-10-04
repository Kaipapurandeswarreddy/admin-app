package in.ambigo.admin;

import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.res.AssetFileDescriptor;
import android.graphics.PixelFormat;
import android.media.AudioAttributes;
import android.media.MediaPlayer;
import android.os.Build;
import android.os.IBinder;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.view.Gravity;
import android.view.LayoutInflater;
import android.view.View;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.TextView;

import androidx.annotation.Nullable;

import java.io.IOException;

public class EmergencyAlertOverlayService extends Service {

    private WindowManager windowManager;
    private View overlayView;
    private MediaPlayer mediaPlayer;
    private Vibrator vibrator;

    @Nullable
    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent != null) {
            showOverlay(intent);
            startAlarm();
        }
        return START_STICKY;
    }

    private void showOverlay(Intent intent) {
        if (overlayView != null) {
            return;
        }

        windowManager = (WindowManager) getSystemService(WINDOW_SERVICE);
        LayoutInflater inflater = (LayoutInflater) getSystemService(LAYOUT_INFLATER_SERVICE);
        overlayView = inflater.inflate(R.layout.overlay_emergency_alert, null);

        int layoutFlag;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            layoutFlag = WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY;
        } else {
            layoutFlag = WindowManager.LayoutParams.TYPE_PHONE;
        }

        WindowManager.LayoutParams params = new WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.WRAP_CONTENT,
                layoutFlag,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE
                        | WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                        | WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED
                        | WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON,
                PixelFormat.TRANSLUCENT);

        params.gravity = Gravity.CENTER;

        TextView driverNameText = overlayView.findViewById(R.id.driver_name_text);
        TextView driverMobileText = overlayView.findViewById(R.id.driver_mobile_text);
        TextView alertDetailText = overlayView.findViewById(R.id.alert_detail_text);

        if (intent.hasExtra("driver_name")) driverNameText.setText("Driver: " + intent.getStringExtra("driver_name"));
        if (intent.hasExtra("driver_mobile")) driverMobileText.setText("Phone: " + intent.getStringExtra("driver_mobile"));

        // "BLS Ambulance • stopped 5 min • trip #3F2A29" — skip blanks.
        StringBuilder detail = new StringBuilder();
        if (intent.hasExtra("amb_type_name")) detail.append(intent.getStringExtra("amb_type_name"));
        if (intent.hasExtra("stopped_minutes")) {
            if (detail.length() > 0) detail.append(" • ");
            detail.append("stopped ").append(intent.getStringExtra("stopped_minutes")).append(" min");
        }
        if (intent.hasExtra("ride_ref")) {
            if (detail.length() > 0) detail.append(" • ");
            detail.append("trip #").append(intent.getStringExtra("ride_ref"));
        }
        if (detail.length() > 0 && alertDetailText != null) alertDetailText.setText(detail.toString());

        Button btnAcknowledge = overlayView.findViewById(R.id.btn_acknowledge);
        
        btnAcknowledge.setOnClickListener(v -> {
            stopSelf(); // Stops the service, which removes the view and stops the alarm
            
            // Launch the app
            Intent launchIntent = getPackageManager().getLaunchIntentForPackage(getPackageName());
            if (launchIntent != null) {
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
                startActivity(launchIntent);
            }
        });

        windowManager.addView(overlayView, params);
    }

    private void startAlarm() {
        vibrator = (Vibrator) getSystemService(Context.VIBRATOR_SERVICE);
        if (vibrator != null) {
            long[] pattern = {0, 1000, 500};
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vibrator.vibrate(VibrationEffect.createWaveform(pattern, 0));
            } else {
                vibrator.vibrate(pattern, 0);
            }
        }

        try {
            // Attempt to load flutter_assets/assets/sounds/ride-notification.mp3
            AssetFileDescriptor afd = getAssets().openFd("flutter_assets/assets/sounds/ride-notification.mp3");
            mediaPlayer = new MediaPlayer();
            mediaPlayer.setDataSource(afd.getFileDescriptor(), afd.getStartOffset(), afd.getLength());
            afd.close();

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                mediaPlayer.setAudioAttributes(new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build());
            }

            mediaPlayer.setLooping(true);
            mediaPlayer.prepare();
            mediaPlayer.start();
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void onDestroy() {
        super.onDestroy();
        if (mediaPlayer != null) {
            mediaPlayer.stop();
            mediaPlayer.release();
            mediaPlayer = null;
        }
        if (vibrator != null) {
            vibrator.cancel();
        }
        if (overlayView != null && windowManager != null) {
            windowManager.removeView(overlayView);
            overlayView = null;
        }
    }
}
