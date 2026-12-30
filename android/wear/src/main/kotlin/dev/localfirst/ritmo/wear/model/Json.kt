package dev.localfirst.ritmo.wear.model

import org.json.JSONArray
import org.json.JSONObject

fun JSONArray?.objects(): List<JSONObject> =
    this?.let { a -> List(a.length()) { a.getJSONObject(it) } } ?: emptyList()

fun JSONArray?.strings(): List<String> =
    this?.let { a -> List(a.length()) { a.getString(it) } } ?: emptyList()

fun JSONArray?.ints(): List<Int> =
    this?.let { a -> List(a.length()) { a.getInt(it) } } ?: emptyList()

fun JSONArray?.pairs(): List<Pair<Int, Int>> =
    this?.let { a ->
        List(a.length()) { a.getJSONArray(it).getInt(0) to a.getJSONArray(it).getInt(1) }
    } ?: emptyList()

fun List<Pair<Int, Int>>.toJson() = JSONArray(map { JSONArray(listOf(it.first, it.second)) })

/** A text that may be missing or come as null. */
fun JSONObject.text(name: String): String? =
    optString(name).takeIf { it.isNotEmpty() && it != "null" }
