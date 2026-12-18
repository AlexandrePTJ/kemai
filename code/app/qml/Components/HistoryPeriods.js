// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
.pragma library

// Periods of the history, in menu order (keys of SessionController::historyPeriod)
const keys = ["week", "month", "last30"]

function name(key) {
    return key === "month" ? qsTr("This month") : key === "last30" ? qsTr("Last 30 days") : qsTr("This week")
}

function nothingTracked(key) {
    return key === "month" ? qsTr("Nothing tracked this month yet") : key === "last30" ? qsTr("Nothing tracked in the last 30 days yet") : qsTr("Nothing tracked this week yet")
}

// Where the filter looks; %1 is left for the dates of the period
function filterScope(key) {
    return key === "month" ? qsTr("The filter looks in this month (%1) only: project, activity, description and tags.") : key === "last30" ? qsTr("The filter looks in the last 30 days (%1) only: project, activity, description and tags.") : qsTr("The filter looks in this week (%1) only: project, activity, description and tags.")
}

// "Oct 26"
function day(date, locale) {
    return date.toLocaleDateString(locale, qsTr("MMM d", "date format"))
}

// "Oct 26 – Nov 1", "Oct 1 – 31", "Dec 28 – Jan 3"
function dates(first, last, locale) {
    if (!first || !last || isNaN(first.getTime()) || isNaN(last.getTime()))
        return ""
    const sameMonth = first.getFullYear() === last.getFullYear() && first.getMonth() === last.getMonth()
    if (!sameMonth)
        return day(first, locale) + " – " + day(last, locale)
    //: Days of one month, e.g. "Oct 1 – 31": %1 is the first day, %2 the last one, %3 the month
    return qsTr("%3 %1 – %2", "dates").arg(first.getDate()).arg(last.getDate()).arg(first.toLocaleDateString(locale, "MMM"))
}
