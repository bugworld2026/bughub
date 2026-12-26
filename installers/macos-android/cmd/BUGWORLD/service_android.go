//go:build android

package main

/*
#include <jni.h>
#include <stdlib.h>

// bugworld_call invokes a static void method on
// org.bugworld.setup.BugworldService with one object argument
// (the application context, or the Gio view). The class is loaded
// through the application context's class loader, because a native
// thread attached with AttachCurrentThread only sees the system
// class loader and FindClass would not find app classes.
// Returns 0 on success, a small positive code on failure.
static int bugworld_call(JavaVM *vm, jobject ctx, jobject arg,
		const char *method, const char *sig) {
	JNIEnv *env = NULL;
	int attached = 0;
	jint res = (*vm)->GetEnv(vm, (void **)&env, JNI_VERSION_1_6);
	if (res == JNI_EDETACHED) {
		if ((*vm)->AttachCurrentThread(vm, &env, NULL) != JNI_OK) {
			return 1;
		}
		attached = 1;
	} else if (res != JNI_OK) {
		return 2;
	}
	int rc = 0;
	jclass ctxCls = (*env)->GetObjectClass(env, ctx);
	jmethodID getClassLoader = ctxCls == NULL ? NULL :
		(*env)->GetMethodID(env, ctxCls, "getClassLoader",
			"()Ljava/lang/ClassLoader;");
	jobject loader = getClassLoader == NULL ? NULL :
		(*env)->CallObjectMethod(env, ctx, getClassLoader);
	jclass loaderCls = loader == NULL ? NULL :
		(*env)->GetObjectClass(env, loader);
	jmethodID loadClass = loaderCls == NULL ? NULL :
		(*env)->GetMethodID(env, loaderCls, "loadClass",
			"(Ljava/lang/String;)Ljava/lang/Class;");
	jstring name = loadClass == NULL ? NULL :
		(*env)->NewStringUTF(env, "org.bugworld.setup.BugworldService");
	jclass svcCls = name == NULL ? NULL :
		(jclass)(*env)->CallObjectMethod(env, loader, loadClass, name);
	jmethodID mid = svcCls == NULL ? NULL :
		(*env)->GetStaticMethodID(env, svcCls, method, sig);
	if (mid == NULL) {
		rc = 3;
	} else {
		(*env)->CallStaticVoidMethod(env, svcCls, mid, arg);
	}
	if ((*env)->ExceptionCheck(env)) {
		(*env)->ExceptionClear(env);
		if (rc == 0) {
			rc = 4;
		}
	}
	if (attached) {
		(*vm)->DetachCurrentThread(vm);
	}
	return rc;
}
*/
import "C"

import (
	"fmt"
	"unsafe"

	"gioui.org/app"
)

// viewHandle extracts the JNI view handle from a Gio view event.
func viewHandle(e app.ViewEvent) uintptr {
	if ev, ok := e.(app.AndroidViewEvent); ok {
		return ev.View
	}
	return 0
}

func callService(method, sig string, arg uintptr) error {
	vm := app.JavaVM()
	ctx := app.AppContext()
	if vm == 0 || ctx == 0 {
		return fmt.Errorf("Android JVM/context not ready")
	}
	cMethod := C.CString(method)
	defer C.free(unsafe.Pointer(cMethod))
	cSig := C.CString(sig)
	defer C.free(unsafe.Pointer(cSig))
	rc := C.bugworld_call(
		(*C.JavaVM)(unsafe.Pointer(vm)),
		C.jobject(unsafe.Pointer(ctx)),
		C.jobject(unsafe.Pointer(arg)),
		cMethod, cSig)
	if rc != 0 {
		return fmt.Errorf("foreground service %s failed (JNI code %d)", method, int(rc))
	}
	return nil
}

// startForegroundService starts BugworldService so the process and
// the Go server goroutines keep running in the background.
func startForegroundService() error {
	return callService("start", "(Landroid/content/Context;)V", app.AppContext())
}

func stopForegroundService() error {
	return callService("stop", "(Landroid/content/Context;)V", app.AppContext())
}

// requestNotificationPermission asks for POST_NOTIFICATIONS on
// Android 13+ using the activity behind the Gio view. Best effort:
// the service runs even if the permission is denied.
func requestNotificationPermission(view uintptr) {
	if view == 0 {
		return
	}
	_ = callService("requestNotifications", "(Landroid/view/View;)V", view)
}
