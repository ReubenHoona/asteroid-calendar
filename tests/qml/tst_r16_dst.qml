/*
 * Copyright (C) 2026 eos-mainline contributors
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * R16 c-apps: the agenda (src/CalendarLogic.js buildItems, span, dayHeader, timeLine) over the
 * nights the clocks change, the 23-hour and the 25-hour day. tst_logic.qml is written to hold in any
 * time zone but is run in UTC, which has no change. Needs a time zone with summer time as a POSIX
 * rule (no zone database needed); every case is skipped under any other TZ:
 *   TZ="CET-1CEST,M3.5.0,M10.5.0/3"   (2026: 29 March 02:00 -> 03:00, 25 October 03:00 -> 02:00)
 * Invented events only.
 */

import QtQuick
import QtTest
import "../../src/CalendarLogic.js" as Logic

TestCase {
    name: "R16CalendarDst"

    readonly property var f: ({
        today: "Today", tomorrow: "Tomorrow", allDay: "All day", until: "Until %1",
        weekdayDate: function (n, d) { return n + " " + d },
        dayName: function (d) { return ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][d.getDay()] },
        otherDay: function (d) { return "day " + d.getDate() },
        time: function (d) { return d.getHours() + ":" + (d.getMinutes() < 10 ? "0" : "") + d.getMinutes() },
        range: function (a, b) { return "range" }
    })

    function init() {
        var winter = new Date(2026, 0, 15, 12, 0).getTimezoneOffset()
        var summer = new Date(2026, 6, 15, 12, 0).getTimezoneOffset()
        if (winter !== -60 || summer !== -120)
            skip("needs TZ=CET-1CEST,M3.5.0,M10.5.0/3 (offsets now " + winter + " / " + summer + ")")
    }

    function occ(id, allDay, start, end) {
        return { event: { instanceId: id, displayLabel: id, allDay: allDay }, startTime: start, endTime: end }
    }
    function eventsOn(items, y, m, d) {
        var out = []
        for (var i = 0; i < items.length; i++) {
            var it = items[i]
            if (it.kind === "event" && it.day.getFullYear() === y && it.day.getMonth() === m && it.day.getDate() === d)
                out.push(it)
        }
        return out
    }
    function find(list, id) {
        for (var i = 0; i < list.length; i++)
            if (list[i].event.instanceId === id)
                return list[i]
        return null
    }

    // the week from Saturday 28 March: 8 day slots, each header at a local midnight, dates in a row
    function test_01_headers_across_spring_change() {
        var today = new Date(2026, 2, 28, 10, 0)
        var rows = []
        for (var i = 0; i < 8; i++)
            rows.push(occ("d" + i, false, new Date(2026, 2, 28 + i, 12, 0), new Date(2026, 2, 28 + i, 13, 0)))
        var items = Logic.buildItems(rows, { today: today, syncedUntil: null, phoneSynced: true })
        var heads = items.filter(function (x) { return x.kind === "header" })
        compare(heads.length, 8)
        for (var k = 0; k < heads.length; k++) {
            verify(Logic.isMidnight(heads[k].day), "header " + k + " at midnight: " + heads[k].day)
            compare(heads[k].day.getDate(), new Date(2026, 2, 28 + k).getDate())
        }
        compare(Logic.dayHeader(heads[1].day, today, f).kind, "tomorrow")
        compare(Logic.dayHeader(heads[2].day, today, f).kind, "other")
    }

    // the 23-hour day: a midnight-to-midnight event is one all-day row, a night event is on two days
    function test_02_spring_day_events() {
        var today = new Date(2026, 2, 28, 10, 0)
        var rows = [
            occ("night", false, new Date(2026, 2, 28, 22, 0), new Date(2026, 2, 29, 1, 30)),
            occ("whole", false, new Date(2026, 2, 29, 0, 0), new Date(2026, 2, 30, 0, 0)),
            occ("allday", true, new Date(2026, 2, 29, 0, 0), new Date(2026, 2, 29, 0, 0)),
            occ("three", true, new Date(2026, 2, 28, 0, 0), new Date(2026, 2, 30, 0, 0)),
            occ("early", false, new Date(2026, 2, 29, 3, 0), new Date(2026, 2, 29, 4, 0))
        ]
        var items = Logic.buildItems(rows, { today: today, syncedUntil: null, phoneSynced: true })
        var sat = eventsOn(items, 2026, 2, 28), sun = eventsOn(items, 2026, 2, 29), mon = eventsOn(items, 2026, 2, 30)
        // the night event: Saturday from 22:00, Sunday until 1:30
        compare(find(sat, "night").dayCount, 2)
        compare(Logic.timeLine(find(sat, "night"), f), "22:00")
        compare(Logic.timeLine(find(sun, "night"), f), "Until 1:30")
        // 00:00 -> next 00:00 (23 real hours): Sunday only, shown as all day
        verify(find(sun, "whole") !== null)
        compare(find(sun, "whole").dayCount, 1)
        verify(find(sun, "whole").allDay)
        verify(find(mon, "whole") === null, "not on Monday")
        verify(find(sat, "whole") === null, "not on Saturday")
        // an all-day event of Sunday (inclusive end)
        compare(find(sun, "allday").dayCount, 1)
        verify(find(mon, "allday") === null)
        // a three-day all-day event: 1/3, 2/3, 3/3
        compare(find(sat, "three").dayIndex, 1)
        compare(find(sun, "three").dayIndex, 2)
        compare(find(mon, "three").dayIndex, 3)
        compare(find(mon, "three").dayCount, 3)
        // the hour after the gap
        compare(find(sun, "early").dayCount, 1)
        // all-day rows first on Sunday
        verify(sun[0].allDay, "first row of Sunday is all day: " + sun[0].event.instanceId)
    }

    // the 25-hour day
    function test_03_autumn_day_events() {
        var today = new Date(2026, 9, 24, 10, 0)
        var rows = [
            occ("whole", false, new Date(2026, 9, 25, 0, 0), new Date(2026, 9, 26, 0, 0)),
            occ("late", false, new Date(2026, 9, 25, 23, 0), new Date(2026, 9, 26, 0, 0)),
            occ("repeat", false, new Date(2026, 9, 25, 1, 30), new Date(2026, 9, 25, 2, 30))
        ]
        var items = Logic.buildItems(rows, { today: today, syncedUntil: null, phoneSynced: true })
        var sun = eventsOn(items, 2026, 9, 25), mon = eventsOn(items, 2026, 9, 26)
        compare(find(sun, "whole").dayCount, 1)
        verify(find(sun, "whole").allDay)
        verify(find(mon, "whole") === null)
        // ends at midnight: not on Monday
        compare(find(sun, "late").dayCount, 1)
        verify(find(mon, "late") === null)
        compare(find(sun, "repeat").dayCount, 1)
        var s = Logic.span(false, new Date(2026, 9, 25, 0, 0), new Date(2026, 9, 26, 0, 0))
        compare(s.count, 1)
    }

    // the list's end: 7 days on from a day before the change is still a local midnight
    function test_04_window_end() {
        var e = Logic.windowEnd(new Date(2026, 2, 27, 18, 0), null)
        verify(Logic.isMidnight(e), "midnight: " + e)
        compare(e.getDate(), 3)
        compare(e.getMonth(), 3)
        compare(Logic.dayNumber(new Date(2026, 2, 30)) - Logic.dayNumber(new Date(2026, 2, 29)), 1)
        compare(Logic.dayNumber(new Date(2026, 9, 26)) - Logic.dayNumber(new Date(2026, 9, 25)), 1)
    }
}
