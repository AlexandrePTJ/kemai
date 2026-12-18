// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
.pragma library

// Wording of durations; the units are translatable

function _pad2(n) {
    return n < 10 ? "0" + n : "" + n
}

// "0h 05m", "1h 30m"
function clock(minutes) {
    return qsTr("%1h %2m").arg(Math.floor(minutes / 60)).arg(_pad2(minutes % 60))
}

// "42m", "1h 05m"
function compact(minutes) {
    return minutes < 60 ? qsTr("%1m").arg(minutes) : clock(minutes)
}

// "45m", "2h", "2h 5m"
function estimate(seconds) {
    const hours = Math.floor(seconds / 3600)
    const minutes = Math.round((seconds % 3600) / 60)
    if (hours === 0)
        return qsTr("%1m").arg(minutes)
    return minutes === 0 ? qsTr("%1h").arg(hours) : qsTr("%1h %2m").arg(hours).arg(minutes)
}
