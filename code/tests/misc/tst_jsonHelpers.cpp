// SPDX-FileCopyrightText: 2026 neargye
// SPDX-License-Identifier: MIT
#include <catch2/catch_test_macros.hpp>
#include <catch2/matchers/catch_matchers.hpp>

#include <QJsonValue>

#include <misc/jsonHelpers.h>

using namespace kemai;

TEST_CASE("JsonHelpers::checkTypeOrThrow names the undefined type", "[json][unit]")
{
    REQUIRE_THROWS_WITH(JsonHelpers::checkTypeOrThrow(QStringLiteral("payload"), QJsonValue(QJsonValue::Undefined), {QJsonValue::Object}),
                        "Invalid type for payload: Undefined");
}
