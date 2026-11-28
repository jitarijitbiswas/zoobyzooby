package com.zoobyzooby.zoobyzooby

import android.media.MediaPlayer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var audioChannel: MethodChannel? = null
    private var player: MediaPlayer? = null
    private val dialogueId = Regex("[a-z]+_[1-5]")

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        audioChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zoobyzooby/kitten_audio")
        audioChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> {
                    val clip = when (call.arguments as? String) {
                        "purr" -> R.raw.purr
                        "sneeze" -> R.raw.sneeze
                        "hello" -> R.raw.hello
                        "tickles" -> R.raw.tickles
                        "fun" -> R.raw.jump_voice
                        "yawn" -> R.raw.yawn
                        else -> null
                    }
                    if (clip == null) {
                        result.error("unknown_clip", "The sound is not bundled.", null)
                    } else {
                        try {
                            playClip(clip)
                            result.success(null)
                        } catch (error: RuntimeException) {
                            stopClip()
                            result.error("audio_unavailable", error.message, null)
                        }
                    }
                }
                "line" -> {
                    val id = call.arguments as? String
                    if (id == null || !dialogueId.matches(id)) {
                        result.error("unknown_line", "The voice line is not bundled.", null)
                    } else {
                        try {
                            playLine(id)
                            result.success(null)
                        } catch (error: Exception) {
                            stopClip()
                            result.error("audio_unavailable", error.message, null)
                        }
                    }
                }
                "stop" -> {
                    stopClip()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun playClip(clip: Int) {
        stopClip()
        val next = MediaPlayer.create(this, clip) ?: return
        startPlayer(next)
    }

    private fun playLine(id: String) {
        stopClip()
        val next = MediaPlayer()
        player = next
        assets.openFd("dialogue/$id.mp3").use {
            next.setDataSource(it.fileDescriptor, it.startOffset, it.length)
        }
        next.prepare()
        startPlayer(next)
    }

    private fun startPlayer(next: MediaPlayer) {
        player = next
        next.setOnCompletionListener { if (player === it) stopClip() }
        next.setOnErrorListener { current, _, _ ->
            if (player === current) stopClip()
            true
        }
        next.start()
    }

    private fun stopClip() {
        val previous = player
        player = null
        previous?.release()
    }

    override fun onStop() {
        stopClip()
        super.onStop()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        audioChannel?.setMethodCallHandler(null)
        audioChannel = null
        stopClip()
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
