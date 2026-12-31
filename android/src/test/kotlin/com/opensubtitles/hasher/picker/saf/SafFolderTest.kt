package com.opensubtitles.hasher.picker.saf

import android.net.Uri
import androidx.documentfile.provider.DocumentFile
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Test
import org.mockito.Mockito.`when`
import org.mockito.Mockito.mock

internal class SafFolderTest {
    private fun document(id: String, vararg children: DocumentFile): DocumentFile {
        val uri = mock(Uri::class.java)
        `when`(uri.toString()).thenReturn(id)
        val file = mock(DocumentFile::class.java)
        `when`(file.uri).thenReturn(uri)
        `when`(file.isDirectory).thenReturn(true)
        `when`(file.listFiles()).thenReturn(arrayOf(*children))
        return file
    }

    @Test
    fun `a subfolder is the listable document from the tree`() {
        val movies = document("tree/movies")
        val root = document("tree/root", movies)

        // The same instance the tree returned, never one rebuilt from its URI.
        assertSame(movies, findBrowsableFolder(root, "tree/movies"))
        assertSame(root, findBrowsableFolder(root, "tree/root"))
        assertNull(findBrowsableFolder(root, "tree/gone"))
    }
}
