# Patched gogio — what was changed and why

The Android APK is built with a locally patched gogio (upstream:
gioui.org/cmd/gogio, Gio v0.7.1 era). Stock gogio cannot build this
app as shipped. The patch touches one file, `gogio/androidbuild.go`,
in three places. The patched binary used for v1.0.0.9 was built from
that source; reproduce by applying the changes below to the same
upstream file and rebuilding gogio. All free.

## 1. Compile .java files from the app package directory

Stock gogio compiles only the `.java` files inside the
`gioui.org/app` package. BUGWORLD needs its own
`BugworldService.java` (the foreground service) compiled into the
APK. After the stock glob of the app package's Java files, add:

```go
// BUGWORLD patch: also compile any .java files in the app package
// directory (BugworldService.java, the foreground service that
// keeps the six localhost servers running in the background).
extraJava, err := filepath.Glob(filepath.Join(bi.pkgDir, "*.java"))
if err != nil {
    return err
}
javaFiles = append(javaFiles, extraJava...)
```

## 2. White adaptive-icon background

Stock gogio uses the same padded transparent icon image as both
adaptive-icon background and foreground; the Samsung launcher
composites the transparent background over black, giving the
Bugball a black edge. The patch makes the background a white colour
resource and keeps only the foreground as the padded transparent
Bugball (blue ball on white, as ruled):

```xml
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/bugball_background" />
    <foreground android:drawable="@mipmap/ic_launcher_adaptive" />
</adaptive-icon>
```

plus a `res/values/bugball_background.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="bugball_background">#FFFFFF</color>
</resources>
```

## 3. Foreground-service manifest declarations

Stock gogio's manifest template has no service. The patch adds, for
targetSdk 36:

```xml
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
```

and inside `<application>`:

```xml
<service android:name="org.bugworld.setup.BugworldService"
    android:exported="false"
    android:foregroundServiceType="specialUse">
    <property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
        android:value="Keeps the six BUGWORLD localhost servers (127.0.0.1 only) running in the background at the user's request, with a visible notification." />
</service>
```

`specialUse` is the honest type: the service serves nothing itself;
it keeps the process (and the Go server goroutines) alive
backgrounded/screen-off, with a visible notification, only while
the user has tapped Start servers. POST_NOTIFICATIONS is requested
at runtime on Android 13+; WAKE_LOCK backs the partial wake lock.

Note: this patch hard-codes the BUGWORLD service name and
permissions into gogio's manifest template. It is a local build
tool change for this app, not a general gogio feature.
