// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
#include "translations.h"

// spdlog headers
#include <spdlog/spdlog.h>

// Qt headers
#include <QCoreApplication>
#include <QDir>

// Project headers
#include <misc/customFmt.h>
#include <misc/uiLanguage.h>

namespace
{
    const auto TranslationsPath = QStringLiteral(":/i18n");
    const auto FilePrefix       = QStringLiteral("Kemai_");
} // namespace

namespace kemai
{
    Translations::Translations(QObject *parent):
    QObject(parent)
    {
        // The languages listed in CMakeLists.txt; English is there for its plural forms
        for (const auto &file : QDir(TranslationsPath).entryList({FilePrefix + "*.qm"}, QDir::Files))
        {
            m_available.append(file.sliced(FilePrefix.size()).chopped(3));
        }

        if (m_englishPlurals.load(FilePrefix + UiLanguage::English, TranslationsPath))
        {
            QCoreApplication::installTranslator(&m_englishPlurals);
        }
        else
        {
            spdlog::warn("Failed to load the English plural forms");
        }
    }

    Translations::~Translations() = default;

    QVariantList Translations::languages() const
    {
        const auto entry = [](const QString &code)
        {
            return QVariantMap{
                {"key",         code                         },
                {"name",        UiLanguage::nativeName(code) },
                {"englishName", UiLanguage::englishName(code)}
            };
        };
        QVariantList result{entry(UiLanguage::English)};
        for (const auto &code : m_available)
        {
            if (code != UiLanguage::English)
            {
                result.append(entry(code));
            }
        }
        return result;
    }

    QString Translations::systemLanguageName() const
    {
        return UiLanguage::nativeName(UiLanguage::resolve(UiLanguage::System, m_available, QLocale::system().uiLanguages()));
    }

    bool Translations::apply(const QString &preference)
    {
        const auto system = QLocale::system();
        const auto code   = UiLanguage::resolve(preference, m_available, system.uiLanguages());
        if (code == m_current)
        {
            return false;
        }
        m_current = code;

        // Before the texts: they hold dates
        QLocale::setDefault(UiLanguage::locale(code, system.territory()));

        QCoreApplication::removeTranslator(&m_translator);
        if (code != UiLanguage::English)
        {
            // Installed after the English plurals, so searched first
            if (m_translator.load(FilePrefix + code, TranslationsPath))
            {
                QCoreApplication::installTranslator(&m_translator);
            }
            else
            {
                spdlog::error("Failed to load the translation {}", code);
            }
        }
        spdlog::info("Interface language: {} ({})", code, preference);
        return true;
    }
} // namespace kemai
