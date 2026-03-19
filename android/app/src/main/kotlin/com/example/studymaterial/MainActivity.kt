//////package com.example.studymaterial
//////
//////import io.flutter.embedding.android.FlutterActivity
//////
//////class MainActivity: FlutterActivity() {
//////}
////
////package com.example.studymaterial
////
////import android.Manifest
////import android.content.pm.PackageManager
////import android.media.MediaScannerConnection
////import android.net.Uri
////import androidx.core.app.ActivityCompat
////import androidx.core.content.ContextCompat
////import io.flutter.embedding.android.FlutterActivity
////import io.flutter.embedding.engine.FlutterEngine
////import io.flutter.plugin.common.MethodChannel
////
////class MainActivity: FlutterActivity() {
////    private val CHANNEL = "com.example.studymaterial/mediapicker"
////    private val REQUEST_STORAGE_PERMISSION = 1
////
////    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
////        super.configureFlutterEngine(flutterEngine)
////        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
////            when (call.method) {
////                "scanFile" -> {
////                    val path = call.argument<String>("path")
////                    if (path != null) {
////                        scanFile(path)
////                        result.success("Scan complete")
////                    } else {
////                        result.error("UNAVAILABLE", "Path not available.", null)
////                    }
////                }
////                "requestStoragePermission" -> {
////                    requestStoragePermission(result)
////                }
////                else -> {
////                    result.notImplemented()
////                }
////            }
////        }
////    }
////
////    private fun scanFile(path: String) {
////        MediaScannerConnection.scanFile(this, arrayOf(path), null, null)
////    }
////
////    private fun requestStoragePermission(result: MethodChannel.Result) {
////        if (ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
////            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), REQUEST_STORAGE_PERMISSION)
////            result.success("Requested")
////        } else {
////            result.success("Granted")
////        }
////    }
////
////    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
////        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
////        if (requestCode == REQUEST_STORAGE_PERMISSION) {
////            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
////            MethodChannel(flutterEngine?.dartExecutor?.binaryMessenger, CHANNEL).invokeMethod("onStoragePermissionResult", granted)
////        }
////    }
////}
//
//package com.example.studymaterial
//
//import android.Manifest
//import android.content.pm.PackageManager
//import android.media.MediaScannerConnection
//import android.net.Uri
//import androidx.core.app.ActivityCompat
//import androidx.core.content.ContextCompat
//import io.flutter.embedding.android.FlutterActivity
//import io.flutter.embedding.engine.FlutterEngine
//import io.flutter.plugin.common.MethodChannel
//
//class MainActivity: FlutterActivity() {
//    private val CHANNEL = "com.example.studymaterial/mediapicker"
//    private val REQUEST_STORAGE_PERMISSION = 1
//
//    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
//        super.configureFlutterEngine(flutterEngine)
//        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
//            when (call.method) {
//                "scanFile" -> {
//                    val path = call.argument<String>("path")
//                    if (path != null) {
//                        scanFile(path)
//                        result.success("Scan complete")
//                    } else {
//                        result.error("UNAVAILABLE", "Path not available.", null)
//                    }
//                }
//                "requestStoragePermission" -> {
//                    requestStoragePermission(result)
//                }
//                else -> {
//                    result.notImplemented()
//                }
//            }
//        }
//    }
//
//    private fun scanFile(path: String) {
//        MediaScannerConnection.scanFile(this, arrayOf(path), null, null)
//    }
//
//    private fun requestStoragePermission(result: MethodChannel.Result) {
//        if (ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
//            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), REQUEST_STORAGE_PERMISSION)
//            result.success("Requested")
//        } else {
//            result.success("Granted")
//        }
//    }
//
//    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
//        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
//        if (requestCode == REQUEST_STORAGE_PERMISSION) {
//            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
//            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, CHANNEL).invokeMethod("onStoragePermissionResult", granted)
//        }
//    }
//}

package com.example.studymaterial

import android.Manifest
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.net.Uri
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.studymaterial/mediapicker"
    private val REQUEST_STORAGE_PERMISSION = 1

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scanFile" -> {
                    val path = call.argument<String>("path")
                    if (path != null) {
                        scanFile(path)
                        result.success("Scan complete")
                    } else {
                        result.error("UNAVAILABLE", "Path not available.", null)
                    }
                }
                "requestStoragePermission" -> {
                    requestStoragePermission(result)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun scanFile(path: String) {
        MediaScannerConnection.scanFile(this, arrayOf(path), null, null)
    }

    private fun requestStoragePermission(result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), REQUEST_STORAGE_PERMISSION)
            result.success("Requested")
        } else {
            result.success("Granted")
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_STORAGE_PERMISSION) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, CHANNEL).invokeMethod("onStoragePermissionResult", granted)
        }
    }
}