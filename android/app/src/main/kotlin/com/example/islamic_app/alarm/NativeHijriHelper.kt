package com.example.islamic_app.alarm

import kotlin.math.floor

/**
 * Pure Kotlin Gregorian-to-Hijri converter matching Dart [HijriDateHelper].
 */
object NativeHijriHelper {
    private val monthsAr = arrayOf(
        "محرم",
        "صفر",
        "ربيع الأول",
        "ربيع الآخر",
        "جمادى الأولى",
        "جمادى الآخرة",
        "رجب",
        "شعبان",
        "رمضان",
        "شوال",
        "ذو القعدة",
        "ذو الحجة",
    )

    private val monthsEn = arrayOf(
        "Muharram",
        "Safar",
        "Rabi' al-Awwal",
        "Rabi' al-Thani",
        "Jumada al-Ula",
        "Jumada al-Akhirah",
        "Rajab",
        "Sha'ban",
        "Ramadan",
        "Shawwal",
        "Dhu al-Qi'dah",
        "Dhu al-Hijjah",
    )

    fun formatHijri(year: Int, month: Int, day: Int): Pair<String, String> {
        var m = month
        var y = year
        if (m < 3) {
            y -= 1
            m += 12
        }

        val a = floor(y / 100.0).toInt()
        val b = 2 - a + floor(a / 4.0).toInt()
        val jd = floor(365.25 * (y + 4716)).toInt() +
            floor(30.6001 * (m + 1)).toInt() +
            day +
            b -
            1524

        var l = jd - 1948440 + 10632
        val n = floor((l - 1) / 10631.0).toInt()
        l = l - 10631 * n + 354
        val j = floor((10985 - l) / 5316.0).toInt() * floor((50 * l) / 17719.0).toInt() +
            floor(l / 5670.0).toInt() * floor((43 * l) / 15238.0).toInt()
        l = l -
            floor((30 - j) / 15.0).toInt() * floor((17719 * j) / 50.0).toInt() -
            floor(j / 16.0).toInt() * floor((15238 * j) / 43.0).toInt() +
            29
        val hMonth = floor((24 * l) / 709.0).toInt()
        val hDay = l - floor((709 * hMonth) / 24.0).toInt()
        val hYear = 30 * n + j - 30

        val safeIdx = (hMonth - 1).coerceIn(0, 11)
        val formattedAr = "$hDay ${monthsAr[safeIdx]} $hYear هـ"
        val formattedEn = "$hDay ${monthsEn[safeIdx]} $hYear AH"
        return formattedAr to formattedEn
    }
}
