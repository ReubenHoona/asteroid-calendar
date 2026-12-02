// Copyright (C) 2026 eos
// SPDX-License-Identifier: GPL-3.0-or-later
//
// R20-B, p-l10n WO-6: CalendarText's guests and reminder units as numerus texts (%n, the language's plural forms, as
// stock's getQuantityString: plurals guests_segment_number_of_guests, Nweeks, Ndays, Nhours, Nminutes), here with the
// English catalogue as the build makes it (the forms from en_GB.ts). Other languages: l10n/tst_r20b_plurals_ru.qml.
import QtQuick
import QtTest
import "../../src"

TestCase {
    name: "R20bCalendarPlurals"

    CalendarText { id: ct }

    function test_01_one_and_other() {
        compare(ct.guests(1), "1 guest")
        compare(ct.guests(3), "3 guests")
        compare(ct.weeks(1), "1 week")
        compare(ct.weeks(2), "2 weeks")
        compare(ct.days(1), "1 day")
        compare(ct.days(4), "4 days")
        compare(ct.hours(1), "1 hour")
        compare(ct.hours(5), "5 hours")
        compare(ct.minutes(1), "1 minute")
        compare(ct.minutes(30), "30 minutes")
    }
}
