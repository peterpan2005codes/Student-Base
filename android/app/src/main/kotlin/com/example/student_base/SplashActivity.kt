package com.example.student_base

import android.app.Activity
import android.animation.AnimatorSet
import android.animation.ObjectAnimator
import android.view.animation.OvershootInterpolator
import android.view.animation.AccelerateDecelerateInterpolator
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.ImageView
import android.widget.TextView
import com.airbnb.lottie.LottieAnimationView

class SplashActivity : Activity() {

    private val splashDuration = 2800L

    private val handler = Handler(Looper.getMainLooper())

    private var navigated = false

    private lateinit var lottieAnimation: LottieAnimationView

    private val navigationRunnable = Runnable {

        if (!isFinishing && !isDestroyed && !navigated) {

            navigated = true

            lottieAnimation.cancelAnimation()

            startActivity(
                android.content.Intent(
                    this,
                    MainActivity::class.java
                )
            )

            overridePendingTransition(
                android.R.anim.fade_in,
                android.R.anim.fade_out
            )

            finish()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        window.statusBarColor =
            android.graphics.Color.rgb(0, 93, 0)

        window.navigationBarColor =
            android.graphics.Color.rgb(0, 93, 0)

        setContentView(R.layout.activity_splash)

        lottieAnimation = findViewById(
            R.id.lottieAnimation
        )

        startSplashAnimations()

        handler.postDelayed(
            navigationRunnable,
            splashDuration
        )
    }

    private fun startSplashAnimations() {

        val logo = findViewById<ImageView>(
            R.id.splashLogo
        )

        val appName = findViewById<TextView>(
            R.id.appName
        )

        val tagline = findViewById<TextView>(
            R.id.appTagline
        )

        // Initial states
        logo.alpha = 0f
        logo.scaleX = 0.5f
        logo.scaleY = 0.5f

        appName.alpha = 0f
        tagline.alpha = 0f

        // Logo animation
        val logoAnimation = AnimatorSet().apply {

            playTogether(

                ObjectAnimator.ofFloat(
                    logo,
                    View.ALPHA,
                    0f,
                    1f
                ),

                ObjectAnimator.ofFloat(
                    logo,
                    View.SCALE_X,
                    0.5f,
                    1f
                ),

                ObjectAnimator.ofFloat(
                    logo,
                    View.SCALE_Y,
                    0.5f,
                    1f
                )
            )

            duration = 750

            interpolator = OvershootInterpolator(1.2f)
        }

        logoAnimation.start()

        // Application name animation
        appName.animate()
            .alpha(1f)
            .setStartDelay(350)
            .setDuration(550)
            .setInterpolator(
                AccelerateDecelerateInterpolator()
            )
            .start()

        // Tagline animation
        tagline.animate()
            .alpha(1f)
            .setStartDelay(650)
            .setDuration(500)
            .start()

        // Start Lottie animation
        lottieAnimation.playAnimation()
    }

    override fun onDestroy() {

        handler.removeCallbacks(
            navigationRunnable
        )

        if (::lottieAnimation.isInitialized) {
            lottieAnimation.cancelAnimation()
        }

        super.onDestroy()
    }
}
