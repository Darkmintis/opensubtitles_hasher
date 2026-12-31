package com.opensubtitles.hasher.picker

import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test
import org.mockito.ArgumentCaptor
import org.mockito.ArgumentMatchers.anyInt
import org.mockito.ArgumentMatchers.anyString
import org.mockito.Mockito.`when`
import org.mockito.Mockito.mock
import org.mockito.Mockito.verify
import org.mockito.Mockito.verifyNoInteractions

internal class MoviePickerTest {
    private val activity = mock(Activity::class.java)
    private val binding = mock(ActivityPluginBinding::class.java)
    private val result = mock(MethodChannel.Result::class.java)
    private val picker = MoviePicker { mock(Context::class.java) }

    @Before
    fun attach() {
        `when`(binding.activity).thenReturn(activity)
        picker.attachActivity(binding)
    }

    @Test
    fun `a configuration change keeps the pick waiting`() {
        picker.pick(MoviePickerOptions(), result)

        picker.detachActivity(forConfigChange = true)

        verifyNoInteractions(result)
    }

    @Test
    fun `losing the activity for good cancels the pick`() {
        picker.pick(MoviePickerOptions(), result)

        picker.detachActivity()

        verify(result).success(null)
    }

    @Test
    fun `the fallback after a denied permission still applies filters`() {
        `when`(activity.checkPermission(anyString(), anyInt(), anyInt()))
            .thenReturn(PackageManager.PERMISSION_DENIED)
        picker.pick(
            MoviePickerOptions(mode = PickerMode.MEDIA_STORE, minDurationMs = 1000),
            result,
        )
        val listener = ArgumentCaptor.forClass(
            PluginRegistry.RequestPermissionsResultListener::class.java,
        )
        verify(binding).addRequestPermissionsResultListener(listener.capture())

        listener.value.onRequestPermissionsResult(
            9022,
            arrayOf("video"),
            intArrayOf(PackageManager.PERMISSION_DENIED),
        )

        // Post-pick validation runs only in this mode.
        assertEquals(PickerMode.SYSTEM_DOCUMENTS, picker.activeOptions.mode)
        assertEquals(1000L, picker.activeOptions.minDurationMs)
    }
}
