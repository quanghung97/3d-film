package com.geniport.astara

import android.app.Application
import com.google.firebase.FirebaseApp
import com.google.firebase.analytics.FirebaseAnalytics

class ConsentApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        // Reset the persisted collection switch before configuring Firebase.
        FirebaseAnalytics.getInstance(this).setAnalyticsCollectionEnabled(false)
        FirebaseApp.initializeApp(this)
    }
}
