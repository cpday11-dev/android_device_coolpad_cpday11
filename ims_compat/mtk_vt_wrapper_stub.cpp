/*
 * Minimal open-source JNI stub for libmtk_vt_wrapper.so.
 * ViLTE is disabled (config_device_vt_available=false); this prevents
 * UnsatisfiedLinkError during ImsVTProvider static initialization.
 */
#include <jni.h>

extern "C" {

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM* /*vm*/, void* /*reserved*/) {
    return JNI_VERSION_1_6;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nFinalization(
        JNIEnv*, jclass, jint) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nInitRefVTP(
        JNIEnv*, jclass) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nInitialization(
        JNIEnv*, jclass, jint, jint, jboolean) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nRequestPeerConfig(
        JNIEnv*, jclass, jint, jstring) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nResponseLocalConfig(
        JNIEnv*, jclass, jint, jstring) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nSetCamera(
        JNIEnv*, jclass, jint, jint) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nSetCameraParameters(
        JNIEnv*, jclass, jint, jobjectArray) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nSetCameraParametersOnly(
        JNIEnv*, jclass, jobjectArray) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nSetDeviceOrientation(
        JNIEnv*, jclass, jint, jint) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nSetDisplaySurface(
        JNIEnv*, jclass, jint, jobject) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nSetPreviewSurface(
        JNIEnv*, jclass, jint, jobject) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nSetSignalLevel(
        JNIEnv*, jclass, jint, jint) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nSetUIMode(
        JNIEnv*, jclass, jint, jint) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nTagSocketWithUid(
        JNIEnv*, jclass, jint) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nTriggerGetOperatorId(
        JNIEnv*, jclass) {
    return 0;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_ims_internal_ImsVTProvider_nUpdateNetworkTable(
        JNIEnv*, jclass, jboolean, jint, jstring) {
    return 0;
}

}  // extern "C"
