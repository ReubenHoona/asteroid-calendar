// Copyright (C) 2026 eos
// SPDX-License-Identifier: GPL-3.0-or-later
//
// R20-B, p-l10n WO-6, with the Russian catalogue (QM=asteroid-calendar.ru.qm; not in the default English run):
// stock's three Russian forms for the guests and the reminder units; one/other by n === 1 gave one form for 2-4 and
// 5-20 alike.
import QtQuick
import QtTest
import "../../../src"

TestCase {
    name: "R20bCalendarPluralsRu"

    CalendarText { id: ct }
    function norm(s) { return String(s).replace(/\u00a0/g, " ") }

    function test_01_three_forms() {
        compare(norm(ct.minutes(1)), "1 минуту")
        compare(norm(ct.minutes(2)), "2 минуты")
        compare(norm(ct.minutes(5)), "5 минут")
        compare(norm(ct.minutes(21)), "21 минуту")
        compare(norm(ct.guests(2)), "2 гостя")
        compare(norm(ct.guests(5)), "5 гостей")
        compare(norm(ct.weeks(3)), "3 недели")
        compare(norm(ct.weeks(5)), "5 недель")
    }
}
