// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
#include <catch2/catch_test_macros.hpp>

#include <misc/uiLanguage.h>

using namespace kemai;

namespace
{
    const QStringList gAvailable{"en", "de", "fr", "nb_NO", "nl"};
} // namespace

TEST_CASE("UiLanguage::resolve - a chosen language wins over the system's", "[language][unit]")
{
    REQUIRE(UiLanguage::resolve("de", gAvailable, {"fr-FR", "fr"}) == "de");
    REQUIRE(UiLanguage::resolve("en", gAvailable, {"fr-FR", "fr"}) == "en");
}

TEST_CASE("UiLanguage::resolve - system default follows the system", "[language][unit]")
{
    REQUIRE(UiLanguage::resolve("system", gAvailable, {"fr-FR", "fr"}) == "fr");
    REQUIRE(UiLanguage::resolve("system", gAvailable, {"fr-CA"}) == "fr");
    REQUIRE(UiLanguage::resolve("system", gAvailable, {"de-AT"}) == "de");
    REQUIRE(UiLanguage::resolve("system", gAvailable, {"nl-BE"}) == "nl");
    REQUIRE(UiLanguage::resolve("system", gAvailable, {"nb-NO"}) == "nb_NO");
    REQUIRE(UiLanguage::resolve("system", gAvailable, {"nb"}) == "nb_NO");
    REQUIRE(UiLanguage::resolve("system", gAvailable, {"en-US", "fr"}) == "en");
}

TEST_CASE("UiLanguage::resolve - without a translation, the next system language, then English", "[language][unit]")
{
    REQUIRE(UiLanguage::resolve("system", gAvailable, {"ja-JP", "ja", "de-AT"}) == "de");
    REQUIRE(UiLanguage::resolve("system", gAvailable, {"ja-JP", "ja"}) == "en");
    REQUIRE(UiLanguage::resolve("system", gAvailable, {}) == "en");
    // Chosen with a Kemai that had it
    REQUIRE(UiLanguage::resolve("tr", gAvailable, {"fr-FR"}) == "fr");
}

TEST_CASE("UiLanguage::locale - names in the language, territory kept when it exists", "[language][unit]")
{
    REQUIRE(UiLanguage::locale("fr", QLocale::Belgium) == QLocale(QLocale::French, QLocale::Belgium));
    REQUIRE(UiLanguage::locale("de", QLocale::Austria).standaloneMonthName(1) == QString::fromUtf8("Jänner"));
    REQUIRE(UiLanguage::locale("de", QLocale::Germany).standaloneMonthName(1) == "Januar");
    // No such pair in CLDR: still the language
    REQUIRE(UiLanguage::locale("fr", QLocale::Japan).language() == QLocale::French);
    REQUIRE(UiLanguage::locale("en", QLocale::France).standaloneMonthName(12) == "December");
}

TEST_CASE("UiLanguage - language names", "[language][unit]")
{
    REQUIRE(UiLanguage::nativeName("en") == "English");
    REQUIRE(UiLanguage::nativeName("fr") == "Français");
    REQUIRE(UiLanguage::englishName("fr") == "French");
    REQUIRE(UiLanguage::nativeName("de") == "Deutsch");
}
