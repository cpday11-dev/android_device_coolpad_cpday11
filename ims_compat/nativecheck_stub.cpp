/*
 * Minimal open-source JNI stub for libnativecheck-jni.so.
 */
#include <jni.h>

extern "C" {

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM* /*vm*/, void* /*reserved*/) {
    return JNI_VERSION_1_6;
}

JNIEXPORT jint JNICALL
Java_com_mediatek_common_jpe_A_aa(JNIEnv*, jobject) {
    return 0;
}

}  // extern "C"
