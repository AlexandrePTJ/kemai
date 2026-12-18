// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
#pragma once

// Qt headers
#include <QObject>
#include <QTranslator>
#include <QVariantList>
#include <QtQmlIntegration/qqmlintegration.h>

namespace kemai
{
    /*!
     * Installs the translations embedded in the application (:/i18n, Qt's own texts included) and sets the default
     * locale to match. The English plural forms are always installed: a text missing from a translation shows in English.
     */
    class Translations : public QObject
    {
        Q_OBJECT
        QML_ELEMENT
        QML_UNCREATABLE("Owned by KemaiContext")

        // Languages to choose from: {key, name (in that language), englishName}, English first
        Q_PROPERTY(QVariantList languages READ languages CONSTANT)
        // The language "system" stands for, in that language
        Q_PROPERTY(QString systemLanguageName READ systemLanguageName CONSTANT)

    public:
        explicit Translations(QObject *parent = nullptr);
        ~Translations() override;

        QVariantList languages() const;
        QString      systemLanguageName() const;

        // `preference`: "system" or a language code. Returns false when the language in use does not change; otherwise
        // the caller refreshes the QML texts (QQmlEngine::retranslate)
        bool apply(const QString &preference);

    private:
        QStringList m_available;
        QString     m_current;
        QTranslator m_englishPlurals;
        QTranslator m_translator;
    };
} // namespace kemai
