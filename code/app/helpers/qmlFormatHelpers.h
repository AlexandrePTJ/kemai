// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
#pragma once

// Qt headers
#include <QDateTime>
#include <QObject>
#include <QtQmlIntegration/qqmlintegration.h>

namespace kemai
{
    class QmlFormatHelpers : public QObject
    {
        Q_OBJECT
        QML_ELEMENT
        QML_SINGLETON
        QML_NAMED_ELEMENT(FormatHelpers)

    public:
        explicit QmlFormatHelpers(QObject *parent = nullptr);

        Q_INVOKABLE static QString formatDuration(qint64 totalSeconds);

        // "Yesterday 16:00 – 18:10": see FormatHelpers::formatTimeRange. The words come from QML (qsTr), so that the
        // binding follows a change of language; `today` is any time of the current day
        Q_INVOKABLE static QString timeRange(const QDateTime &beginAt, const QDateTime &endAt, const QDateTime &today, const QString &todayWord, const QString &yesterdayWord, const QString &nowWord, const QString &dateFormat);

        // Capitals of the interface language, instead of toUpperCase() and Font.AllUppercase which ignore it.
        // Give it a text from qsTr, so that the binding follows a change of language
        Q_INVOKABLE static QString upper(const QString &text);
    };
} // namespace kemai
