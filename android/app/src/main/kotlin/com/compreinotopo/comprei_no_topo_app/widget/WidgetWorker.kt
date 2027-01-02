package com.compreinotopo.comprei_no_topo_app.widget

import android.content.Context
import android.content.pm.PackageManager
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import com.google.android.gms.tasks.Tasks
import com.google.firebase.auth.FirebaseAuth
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/** Updates the snapshot with the app closed. No Flutter engine starts. */
internal class WidgetWorker(context: Context, params: WorkerParameters) : Worker(context, params) {
    override fun doWork(): Result {
        val again = WidgetRefresh(WidgetStore(applicationContext), NativeSession(), WidgetApi(apiBaseUrl())::read).run()
        HomeWidget.redrawAll(applicationContext)
        return if (again && runAttemptCount < RETRIES) Result.retry() else Result.success()
    }

    private fun apiBaseUrl(): String {
        val info = applicationContext.packageManager
            .getApplicationInfo(applicationContext.packageName, PackageManager.GET_META_DATA)
        return requireNotNull(info.metaData.getString("widget.apiBaseUrl")).trimEnd('/')
    }

    private class NativeSession : WidgetSession {
        /** Lazy: a locked widget does not even look for the session. */
        private val auth by lazy { FirebaseAuth.getInstance().also(::waitForUser) }

        override val uid get() = auth.currentUser?.uid

        override fun token(renew: Boolean) = try {
            auth.currentUser?.getIdToken(renew)?.let { Tasks.await(it, 30, TimeUnit.SECONDS).token }
        } catch (_: Exception) {
            null
        }

        /** The user can be null for a moment while the SDK reads the stored session. */
        private fun waitForUser(auth: FirebaseAuth) {
            if (auth.currentUser != null) return
            val ready = CountDownLatch(1)
            val listener = FirebaseAuth.AuthStateListener { if (it.currentUser != null) ready.countDown() }
            auth.addAuthStateListener(listener)
            ready.await(5, TimeUnit.SECONDS)
            auth.removeAuthStateListener(listener)
        }
    }

    companion object {
        private const val PERIODIC = "home_widget"
        private const val ONCE = "home_widget_once"
        private const val RETRIES = 3
        private val online = Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build()

        fun schedule(context: Context) {
            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                PERIODIC,
                ExistingPeriodicWorkPolicy.KEEP,
                PeriodicWorkRequestBuilder<WidgetWorker>(15, TimeUnit.MINUTES).setConstraints(online).build(),
            )
        }

        fun runNow(context: Context) {
            // Replaces: one that waits for its next attempt would hold this one back.
            WorkManager.getInstance(context).enqueueUniqueWork(
                ONCE,
                ExistingWorkPolicy.REPLACE,
                OneTimeWorkRequestBuilder<WidgetWorker>().setConstraints(online).build(),
            )
        }

        fun cancel(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(PERIODIC)
            WorkManager.getInstance(context).cancelUniqueWork(ONCE)
        }
    }
}
