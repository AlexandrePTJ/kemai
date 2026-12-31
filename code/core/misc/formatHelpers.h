// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
#pragma once

// Qt headers
#include <QDate>
#include <QDateTime>
#include <QLocale>
#include <QString>

namespace kemai
{
    // Words of a time range, translated by the app
    struct TimeRangeWords
    {
        QString today;
        QString yesterday;
        QString now;
        QString dateFormat; // QLocale format of the other days, e.g. "ddd, MMM d"
    };

    class FormatHelpers
    {
    public:
        // Returns a full HH:MM:SS string, e.g. "01:23:45". Suitable for live timers.
        static QString formatDuration(qint64 totalSeconds);

        // Returns "HH:mm – HH:mm" in local time, prefixed by the day when it is not `today`
        // ("Yesterday 16:00 – 18:10", "Mon, Sep 15 16:00 – 18:10"). An invalid endAt reads
        // "now"; an end on another day than the begin gets its own day ("… – Today 01:30").
        // The caller words it: the core holds no user-facing text.
        static QString formatTimeRange(const QDateTime &beginAt, const QDateTime &endAt, const QDate &today, const TimeRangeWords &words);

        // Text in the capitals of the locale's language: Turkish "i" gives "İ", Greek capitals lose their accent.
        // QLocale::toUpper alone depends on the platform for both.
        static QString upper(const QString &text, const QLocale &locale = QLocale());
    };
} // namespace kemai
