// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
#include "qmlFormatHelpers.h"

// Project headers
#include <misc/formatHelpers.h>

namespace kemai
{
    QmlFormatHelpers::QmlFormatHelpers(QObject *parent):
    QObject(parent)
    {
    }

    QString QmlFormatHelpers::formatDuration(qint64 totalSeconds)
    {
        return FormatHelpers::formatDuration(totalSeconds);
    }

    QString QmlFormatHelpers::timeRange(const QDateTime &beginAt, const QDateTime &endAt, const QDateTime &today, const QString &todayWord, const QString &yesterdayWord, const QString &nowWord, const QString &dateFormat)
    {
        return FormatHelpers::formatTimeRange(beginAt, endAt, today.toLocalTime().date(), {.today = todayWord, .yesterday = yesterdayWord, .now = nowWord, .dateFormat = dateFormat});
    }

    QString QmlFormatHelpers::upper(const QString &text)
    {
        return FormatHelpers::upper(text);
    }
} // namespace kemai
