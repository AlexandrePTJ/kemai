// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
#include "uiLanguage.h"

// STL headers
#include <algorithm>

namespace
{
    QString languagePart(const QString &code)
    {
        return code.section('_', 0, 0);
    }
} // namespace

namespace kemai
{
    QString UiLanguage::resolve(const QString &preference, const QStringList &available, const QStringList &systemLanguages)
    {
        if (preference == English || available.contains(preference))
        {
            return preference;
        }

        for (auto tag : systemLanguages)
        {
            // BCP 47 ("nb-NO") to file name ("nb_NO")
            tag.replace('-', '_');
            if (available.contains(tag))
            {
                return tag;
            }
            const auto language = languagePart(tag);
            if (language == English)
            {
                return English;
            }
            const auto it = std::ranges::find(available, language, languagePart);
            if (it != available.cend())
            {
                return *it;
            }
        }
        return English;
    }

    QLocale UiLanguage::locale(const QString &code, QLocale::Territory territory)
    {
        const auto language = QLocale(code).language();
        const auto local    = QLocale(language, territory);
        // Qt falls back to another language or territory when it has no such pair
        return local.language() == language ? local : QLocale(code);
    }

    QString UiLanguage::nativeName(const QString &code)
    {
        // Qt says "American English"
        if (code == English)
        {
            return QStringLiteral("English");
        }
        const QLocale locale(code);
        auto          name = locale.nativeLanguageName();
        // Many languages write their name in lower case
        return name.isEmpty() ? code : locale.toUpper(name.left(1)) + name.mid(1);
    }

    QString UiLanguage::englishName(const QString &code)
    {
        return QLocale::languageToString(QLocale(code).language());
    }
} // namespace kemai
