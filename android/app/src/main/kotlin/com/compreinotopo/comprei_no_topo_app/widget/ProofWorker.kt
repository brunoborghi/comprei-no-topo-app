package com.compreinotopo.comprei_no_topo_app.widget

import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process
import android.os.SystemClock
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import androidx.work.workDataOf
import com.google.android.gms.tasks.Tasks
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.auth.FirebaseUser
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.CountDownLatch
import java.util.concurrent.ExecutionException
import java.util.concurrent.TimeUnit

/**
 * Answers the question the documentation leaves open: with the app closed, does the
 * native Firebase session still mint a token the API accepts? No Flutter engine starts.
 */
internal class ProofWorker(context: Context, params: WorkerParameters) : Worker(context, params) {
    override fun doWork(): Result {
        val at = System.currentTimeMillis()
        val age = (SystemClock.elapsedRealtime() - Process.getStartElapsedRealtime()) / 1000
        var signedIn = false
        var renewed = false
        var status: Int? = null
        var error: String? = null
        try {
            val user = currentUser()
            signedIn = user != null
            if (user != null) {
                val token = Tasks.await(user.getIdToken(false), 30, TimeUnit.SECONDS)
                renewed = token.issuedAtTimestamp * 1000 >= at - CLOCK_SLACK_MS
                status = token.token?.let(::authMe)
            }
        } catch (e: ExecutionException) {
            error = (e.cause ?: e).javaClass.simpleName
        } catch (e: Exception) {
            error = e.javaClass.simpleName
        }
        ProofLog(applicationContext).add(
            ProofRun(at, inputData.getBoolean(MANUAL, false), age, signedIn, renewed, status, error, bucket()),
        )
        ProofWidget.redrawAll(applicationContext)
        // A failure is a result of the proof, so it is written down and never retried.
        return Result.success()
    }

    /** The user can be null for a moment while the SDK reads the stored session. */
    private fun currentUser(): FirebaseUser? {
        val auth = FirebaseAuth.getInstance()
        auth.currentUser?.let { return it }
        val ready = CountDownLatch(1)
        val listener = FirebaseAuth.AuthStateListener { if (it.currentUser != null) ready.countDown() }
        auth.addAuthStateListener(listener)
        ready.await(5, TimeUnit.SECONDS)
        auth.removeAuthStateListener(listener)
        return auth.currentUser
    }

    private fun authMe(token: String): Int {
        val connection = URL("${apiBaseUrl()}/api/auth/me").openConnection() as HttpURLConnection
        return try {
            connection.connectTimeout = TIMEOUT_MS
            connection.readTimeout = TIMEOUT_MS
            connection.instanceFollowRedirects = false
            connection.setRequestProperty("Authorization", "Bearer $token")
            connection.responseCode
        } finally {
            connection.disconnect()
        }
    }

    private fun apiBaseUrl(): String {
        val info = applicationContext.packageManager
            .getApplicationInfo(applicationContext.packageName, PackageManager.GET_META_DATA)
        return requireNotNull(info.metaData.getString("widget.apiBaseUrl")).trimEnd('/')
    }

    private fun bucket(): Int? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
        applicationContext.getSystemService(UsageStatsManager::class.java)?.appStandbyBucket
    } else {
        null
    }

    companion object {
        private const val PERIODIC = "widget_proof"
        private const val ONCE = "widget_proof_once"
        private const val MANUAL = "manual"
        private const val TIMEOUT_MS = 25_000
        private const val CLOCK_SLACK_MS = 120_000

        fun schedule(context: Context) {
            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                PERIODIC,
                ExistingPeriodicWorkPolicy.KEEP,
                PeriodicWorkRequestBuilder<ProofWorker>(15, TimeUnit.MINUTES).build(),
            )
        }

        fun runNow(context: Context) {
            WorkManager.getInstance(context).enqueueUniqueWork(
                ONCE,
                ExistingWorkPolicy.KEEP,
                OneTimeWorkRequestBuilder<ProofWorker>().setInputData(workDataOf(MANUAL to true)).build(),
            )
        }

        fun cancel(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(PERIODIC)
        }
    }
}
