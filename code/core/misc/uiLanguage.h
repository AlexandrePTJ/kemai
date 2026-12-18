// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
#pragma once

// Qt headers
#include <QLocale>
#include <QString>
#include <QStringList>

namespace kemai
{
    // Which language the interface uses. Codes are those of the translation files ("fr", "nb_NO"); "en" is the source
    // language, always available
    struct UiLanguage
    {
        static constexpr auto System  = "system";
        static constexpr auto English = "en";

        // `preference`: System or a code. System, or a language Kemai does not have, gives the first of the system's
        // languages (QLocale::uiLanguages) that is available, else English
        static QString resolve(const QString &preference, const QStringList &available, const QStringList &systemLanguages);

        // Locale of the dates and numbers: day and month names in `code`, conventions of `territory` when it exists
        static QLocale locale(const QString &code, QLocale::Territory territory);

        // The language in its own language ("Français") and in English ("French")
        static QString nativeName(const QString &code);
        static QString englishName(const QString &code);
    };
} // namespace kemai
