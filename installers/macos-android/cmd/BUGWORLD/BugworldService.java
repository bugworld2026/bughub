// BUGWORLD foreground service (stage two, background running).
//
// The six localhost servers run as Go goroutines inside the app
// process. This service does not serve anything itself: it keeps
// that process alive, with a visible notification and a partial
// wake lock, while the app is backgrounded or the screen is off.
// It is started and stopped from Go (JNI) by the Start servers /
// Stop servers / Delete buttons. Compiled into the APK by the
// locally patched gogio, which also declares this service and its
// permissions in the manifest.
package org.bugworld.setup;

import android.app.Activity;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.pm.ServiceInfo;
import android.os.Build;
import android.os.IBinder;
import android.os.PowerManager;
import android.view.View;

public final class BugworldService extends Service {
	private static final String CHANNEL_ID = "bugworld_servers";
	private static final int NOTIFICATION_ID = 5026;

	private PowerManager.WakeLock wakeLock;

	// start is called from Go via JNI with the application context.
	public static void start(Context ctx) {
		Intent intent = new Intent(ctx, BugworldService.class);
		if (Build.VERSION.SDK_INT >= 26) {
			ctx.startForegroundService(intent);
		} else {
			ctx.startService(intent);
		}
	}

	// stop is called from Go via JNI with the application context.
	public static void stop(Context ctx) {
		ctx.stopService(new Intent(ctx, BugworldService.class));
	}

	// requestNotifications is called from Go via JNI with the Gio
	// view, whose context is the activity. On Android 13+ the
	// notification permission is runtime; if it is denied the
	// foreground service still runs, but its notification is hidden
	// from the shade (it remains visible in the task manager).
	public static void requestNotifications(View view) {
		if (Build.VERSION.SDK_INT < 33 || view == null) {
			return;
		}
		Context ctx = view.getContext();
		if (!(ctx instanceof Activity)) {
			return;
		}
		Activity activity = (Activity) ctx;
		if (activity.checkSelfPermission("android.permission.POST_NOTIFICATIONS")
				!= PackageManager.PERMISSION_GRANTED) {
			activity.requestPermissions(
					new String[] {"android.permission.POST_NOTIFICATIONS"}, 5026);
		}
	}

	@Override public void onCreate() {
		super.onCreate();
		if (Build.VERSION.SDK_INT >= 26) {
			NotificationChannel channel = new NotificationChannel(
					CHANNEL_ID, "BUGWORLD servers",
					NotificationManager.IMPORTANCE_LOW);
			channel.setDescription(
					"Shown while the six BUGWORLD localhost servers run in the background.");
			NotificationManager manager =
					(NotificationManager) getSystemService(NOTIFICATION_SERVICE);
			if (manager != null) {
				manager.createNotificationChannel(channel);
			}
		}
		Intent open = new Intent();
		open.setClassName(getPackageName(), "org.gioui.GioActivity");
		open.setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP);
		int pendingFlags = PendingIntent.FLAG_UPDATE_CURRENT;
		if (Build.VERSION.SDK_INT >= 23) {
			pendingFlags |= PendingIntent.FLAG_IMMUTABLE;
		}
		PendingIntent contentIntent =
				PendingIntent.getActivity(this, 0, open, pendingFlags);

		Notification.Builder builder;
		if (Build.VERSION.SDK_INT >= 26) {
			builder = new Notification.Builder(this, CHANNEL_ID);
		} else {
			builder = new Notification.Builder(this);
		}
		Notification notification = builder
				.setContentTitle("BUGWORLD servers running")
				.setContentText("Six localhost servers (5026/5005/5004 and "
						+ "5126/5105/5104) are running in the background. "
						+ "Tap to open BUGWORLD and stop them.")
				.setSmallIcon(android.R.drawable.sym_def_app_icon)
				.setContentIntent(contentIntent)
				.setOngoing(true)
				.build();
		if (Build.VERSION.SDK_INT >= 34) {
			startForeground(NOTIFICATION_ID, notification,
					ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE);
		} else {
			startForeground(NOTIFICATION_ID, notification);
		}

		PowerManager power = (PowerManager) getSystemService(POWER_SERVICE);
		if (power != null) {
			wakeLock = power.newWakeLock(
					PowerManager.PARTIAL_WAKE_LOCK, "BUGWORLD:servers");
			wakeLock.setReferenceCounted(false);
			wakeLock.acquire();
		}
	}

	@Override public int onStartCommand(Intent intent, int flags, int startId) {
		return START_STICKY;
	}

	@Override public void onDestroy() {
		if (wakeLock != null && wakeLock.isHeld()) {
			wakeLock.release();
		}
		wakeLock = null;
		if (Build.VERSION.SDK_INT >= 24) {
			stopForeground(STOP_FOREGROUND_REMOVE);
		} else {
			stopForeground(true);
		}
		super.onDestroy();
	}

	@Override public IBinder onBind(Intent intent) {
		return null;
	}
}
