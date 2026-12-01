import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins
import "CalendarData.js" as CalendarData

PluginComponent {
    id: root

    layerNamespacePlugin: "persian-calendar"

    property string barDate: ""
    property string fullDate: ""
    property string latinBarDate: ""
    property string latinFullDate: ""

    property string dateFormat: pluginData.dateFormat || "full"
    property string customFormat: pluginData.customFormat || "{weekday} {day} {month} {year}"
    property bool usePersianDigits: pluginData.usePersianDigits !== undefined
                                     ? pluginData.usePersianDigits : true
    property bool showIcon: pluginData.showIcon !== undefined
                            ? pluginData.showIcon : true
    property string fontFamily: pluginData.fontFamily || "Vazirmatn"
    property bool showHolidays: pluginData.showHolidays !== undefined
                                ? pluginData.showHolidays : true
    property bool showImportantDays: pluginData.showImportantDays !== undefined
                                     ? pluginData.showImportantDays : true
    property bool highlightFridays: pluginData.highlightFridays !== undefined
                                    ? pluginData.highlightFridays : true
    property bool showAdjacentDays: pluginData.showAdjacentDays !== undefined
                                    ? pluginData.showAdjacentDays : true
    property string customEvents: pluginData.customEvents || ""
    property bool showLatinDate: pluginData.showLatinDate !== undefined
                                 ? pluginData.showLatinDate : true
    property string bilingualLayout: pluginData.bilingualLayout || "below"
    property string latinDateFormat: pluginData.latinDateFormat || "short"

    property int todayYear: 0
    property int todayMonth: 0
    property int todayDay: 0

    property int viewYear: 0
    property int viewMonth: 0

    property int selectedYear: 0
    property int selectedMonth: 0
    property int selectedDay: 0
    property var selectedEvents: []
    property var monthCells: []

    readonly property var persianMonths: [
        "فروردین", "اردیبهشت", "خرداد",
        "تیر", "مرداد", "شهریور",
        "مهر", "آبان", "آذر",
        "دی", "بهمن", "اسفند"
    ]

    readonly property var persianWeekdays: [
        "یکشنبه", "دوشنبه", "سه‌شنبه",
        "چهارشنبه", "پنج‌شنبه", "جمعه", "شنبه"
    ]

    readonly property var latinMonths: [
        "Farvardin", "Ordibehesht", "Khordad",
        "Tir", "Mordad", "Shahrivar",
        "Mehr", "Aban", "Azar",
        "Dey", "Bahman", "Esfand"
    ]

    readonly property var latinWeekdays: [
        "Yekshanbeh", "Doshanbeh", "Seshanbeh",
        "Chaharshanbeh", "Panjshanbeh", "Jomeh", "Shanbeh"
    ]

    // Saturday-first order for the month grid.
    readonly property var gridWeekdays: [
        "ش", "ی", "د", "س", "چ", "پ", "ج"
    ]

    readonly property var persianDigits: [
        "۰", "۱", "۲", "۳", "۴",
        "۵", "۶", "۷", "۸", "۹"
    ]

    function div(a, b) {
        return Math.floor(a / b)
    }

    function mod(a, b) {
        return a - Math.floor(a / b) * b
    }

    function pad2(value) {
        return value < 10 ? "0" + value : String(value)
    }

    function localizeDigits(value) {
        var text = String(value)

        if (!root.usePersianDigits)
            return text

        return text.replace(/[0-9]/g, function(digit) {
            return root.persianDigits[Number(digit)]
        })
    }

    function gregorianToJalali(gy, gm, gd) {
        var gregorianMonthDays = [
            0, 31, 59, 90, 120, 151,
            181, 212, 243, 273, 304, 334
        ]

        var jy

        if (gy > 1600) {
            jy = 979
            gy -= 1600
        } else {
            jy = 0
            gy -= 621
        }

        var gy2 = gm > 2 ? gy + 1 : gy

        var days =
            365 * gy
            + div(gy2 + 3, 4)
            - div(gy2 + 99, 100)
            + div(gy2 + 399, 400)
            - 80
            + gd
            + gregorianMonthDays[gm - 1]

        jy += 33 * div(days, 12053)
        days = mod(days, 12053)

        jy += 4 * div(days, 1461)
        days = mod(days, 1461)

        if (days > 365) {
            jy += div(days - 1, 365)
            days = mod(days - 1, 365)
        }

        var jm
        var jd

        if (days < 186) {
            jm = 1 + div(days, 31)
            jd = 1 + mod(days, 31)
        } else {
            jm = 7 + div(days - 186, 30)
            jd = 1 + mod(days - 186, 30)
        }

        return [jy, jm, jd]
    }

    function jalaliToGregorian(jy, jm, jd) {
        jy += 1595

        var days =
            -355668
            + 365 * jy
            + div(jy, 33) * 8
            + div(mod(jy, 33) + 3, 4)
            + jd
            + (jm < 7 ? (jm - 1) * 31 : (jm - 7) * 30 + 186)

        var gy = 400 * div(days, 146097)
        days = mod(days, 146097)

        if (days > 36524) {
            gy += 100 * div(days - 1, 36524)
            days = mod(days - 1, 36524)

            if (days >= 365)
                days += 1
        }

        gy += 4 * div(days, 1461)
        days = mod(days, 1461)

        if (days > 365) {
            gy += div(days - 1, 365)
            days = mod(days - 1, 365)
        }

        var gd = days + 1
        var leap = (gy % 4 === 0 && gy % 100 !== 0) || gy % 400 === 0
        var monthDays = [
            0, 31, leap ? 29 : 28, 31, 30, 31, 30,
            31, 31, 30, 31, 30, 31
        ]

        var gm = 1
        while (gm <= 12 && gd > monthDays[gm]) {
            gd -= monthDays[gm]
            gm += 1
        }

        return [gy, gm, gd]
    }

    function isJalaliLeap(year) {
        var remainder = mod(year, 33)
        return [1, 5, 9, 13, 17, 22, 26, 30].indexOf(remainder) !== -1
    }

    function daysInMonth(year, month) {
        if (month <= 6)
            return 31
        if (month <= 11)
            return 30
        return isJalaliLeap(year) ? 30 : 29
    }

    function replaceTokens(format, parts) {
        return format
            .replace(/\{weekday\}/g, parts.weekday)
            .replace(/\{day\}/g, String(parts.day))
            .replace(/\{day2\}/g, pad2(parts.day))
            .replace(/\{month\}/g, parts.month)
            .replace(/\{monthNumber\}/g, String(parts.monthNumber))
            .replace(/\{month2\}/g, pad2(parts.monthNumber))
            .replace(/\{year\}/g, String(parts.year))
    }

    function renderBarFormat(parts) {
        var output

        switch (root.dateFormat) {
        case "withoutWeekday":
            output = "{day} {month} {year}"
            break
        case "short":
            output = "{day} {month}"
            break
        case "numeric":
            output = "{year}/{month2}/{day2}"
            break
        case "custom":
            output = root.customFormat
            break
        case "full":
        default:
            output = "{weekday} {day} {month} {year}"
            break
        }

        return localizeDigits(replaceTokens(output, parts))
    }

    function renderLatinFormat(parts) {
        var output

        switch (root.latinDateFormat) {
        case "full":
            output = "{weekday} {day} {month} {year}"
            break
        case "withoutWeekday":
            output = "{day} {month} {year}"
            break
        case "numeric":
            output = "{year}/{month2}/{day2}"
            break
        case "short":
        default:
            output = "{day} {month}"
            break
        }

        return replaceTokens(output, parts)
    }

    function latinDateFor(year, month, day, includeWeekday) {
        var gregorian = jalaliToGregorian(year, month, day)
        var weekday = new Date(
            gregorian[0],
            gregorian[1] - 1,
            gregorian[2]
        ).getDay()

        var parts = {
            weekday: root.latinWeekdays[weekday],
            day: day,
            month: root.latinMonths[month - 1],
            monthNumber: month,
            year: year
        }

        if (includeWeekday)
            return replaceTokens("{weekday} {day} {month} {year}", parts)

        return replaceTokens("{day} {month} {year}", parts)
    }

    function normalizeMonth(year, month) {
        while (month < 1) {
            month += 12
            year -= 1
        }

        while (month > 12) {
            month -= 12
            year += 1
        }

        return [year, month]
    }

    function customEventsForDate(year, month, day) {
        var output = []
        var entries = root.customEvents.split(";")

        for (var i = 0; i < entries.length; i++) {
            var entry = entries[i].trim()
            if (!entry)
                continue

            var separator = entry.indexOf("|")
            if (separator < 0)
                continue

            var dateText = entry.substring(0, separator).trim()
            var title = entry.substring(separator + 1).trim()
            var dateParts = dateText.split("/")

            if (dateParts.length !== 3 || !title)
                continue

            if (Number(dateParts[0]) === year
                    && Number(dateParts[1]) === month
                    && Number(dateParts[2]) === day) {
                output.push({
                    title: title,
                    type: "custom"
                })
            }
        }

        return output
    }

    function eventsForDate(year, month, day) {
        var events = CalendarData.eventsForDate(
            year,
            month,
            day,
            root.showHolidays,
            root.showImportantDays
        )
        var custom = customEventsForDate(year, month, day)

        for (var i = 0; i < custom.length; i++)
            events.push(custom[i])

        return events
    }

    function hasEventType(events, type) {
        for (var i = 0; i < events.length; i++) {
            if (events[i].type === type)
                return true
        }
        return false
    }

    function generateMonthCells() {
        var firstGregorian = jalaliToGregorian(root.viewYear, root.viewMonth, 1)
        var firstJsWeekday = new Date(
            firstGregorian[0],
            firstGregorian[1] - 1,
            firstGregorian[2]
        ).getDay()

        // JS: Sunday=0 ... Saturday=6
        // Grid: Saturday=0 ... Friday=6
        var firstGridIndex = (firstJsWeekday + 1) % 7
        var currentMonthDays = daysInMonth(root.viewYear, root.viewMonth)

        var previous = normalizeMonth(root.viewYear, root.viewMonth - 1)
        var next = normalizeMonth(root.viewYear, root.viewMonth + 1)
        var previousMonthDays = daysInMonth(previous[0], previous[1])

        var cells = []

        for (var index = 0; index < 42; index++) {
            var day = index - firstGridIndex + 1
            var cellYear = root.viewYear
            var cellMonth = root.viewMonth
            var cellDay = day
            var currentMonth = true

            if (day < 1) {
                cellYear = previous[0]
                cellMonth = previous[1]
                cellDay = previousMonthDays + day
                currentMonth = false
            } else if (day > currentMonthDays) {
                cellYear = next[0]
                cellMonth = next[1]
                cellDay = day - currentMonthDays
                currentMonth = false
            }

            var dateEvents = eventsForDate(cellYear, cellMonth, cellDay)

            cells.push({
                year: cellYear,
                month: cellMonth,
                day: cellDay,
                currentMonth: currentMonth,
                weekdayIndex: index % 7,
                events: dateEvents,
                holiday: hasEventType(dateEvents, "holiday"),
                important: hasEventType(dateEvents, "important"),
import qs.DCommon.Widgets
                custom: hasEventType(dateEvents, "custom"),
                today: cellYear === root.todayYear
                       && cellMonth === root.todayMonth
                       && cellDay === root.todayDay
            })
        }

        root.monthCells = cells
    }

    function selectDate(year, month, day, navigate) {
        if (navigate && (year !== root.viewYear || month !== root.viewMonth)) {
            root.viewYear = year
            root.viewMonth = month
            generateMonthCells()
        }

        root.selectedYear = year
        root.selectedMonth = month
        root.selectedDay = day
        root.selectedEvents = eventsForDate(year, month, day)
    }

    function selectedGregorianText() {
        if (!root.selectedYear)
            return ""

        var date = jalaliToGregorian(
            root.selectedYear,
            root.selectedMonth,
            root.selectedDay
        )

        return date[0] + "-" + pad2(date[1]) + "-" + pad2(date[2])
    }

    function selectedWeekdayText() {
        if (!root.selectedYear)
            return ""

        var date = jalaliToGregorian(
            root.selectedYear,
            root.selectedMonth,
            root.selectedDay
        )
        var weekday = new Date(date[0], date[1] - 1, date[2]).getDay()
        return root.persianWeekdays[weekday]
    }

    function selectedDateText() {
        if (!root.selectedYear)
            return ""

        return selectedWeekdayText()
            + " "
            + localizeDigits(root.selectedDay)
            + " "
            + root.persianMonths[root.selectedMonth - 1]
            + " "
            + localizeDigits(root.selectedYear)
    }

    function selectedLatinDateText() {
        if (!root.selectedYear)
            return ""

        return latinDateFor(
            root.selectedYear,
            root.selectedMonth,
            root.selectedDay,
            true
        )
    }

    function goToToday() {
        root.viewYear = root.todayYear
        root.viewMonth = root.todayMonth
        generateMonthCells()
        selectDate(root.todayYear, root.todayMonth, root.todayDay, false)
    }

    function changeMonth(offset) {
        var normalized = normalizeMonth(root.viewYear, root.viewMonth + offset)
        root.viewYear = normalized[0]
        root.viewMonth = normalized[1]
        generateMonthCells()
        selectDate(root.viewYear, root.viewMonth, 1, false)
    }

    function updateToday() {
        var now = new Date()
        var jalali = gregorianToJalali(
            now.getFullYear(),
            now.getMonth() + 1,
            now.getDate()
        )

        root.todayYear = jalali[0]
        root.todayMonth = jalali[1]
        root.todayDay = jalali[2]

        var parts = {
            weekday: root.persianWeekdays[now.getDay()],
            day: jalali[2],
            month: root.persianMonths[jalali[1] - 1],
            monthNumber: jalali[1],
            year: jalali[0]
        }

        var latinParts = {
            weekday: root.latinWeekdays[now.getDay()],
            day: jalali[2],
            month: root.latinMonths[jalali[1] - 1],
            monthNumber: jalali[1],
            year: jalali[0]
        }

        root.barDate = renderBarFormat(parts)
        root.fullDate = localizeDigits(
            replaceTokens("{weekday} {day} {month} {year}", parts)
        )
        root.latinBarDate = renderLatinFormat(latinParts)
        root.latinFullDate = replaceTokens(
            "{weekday} {day} {month} {year}",
            latinParts
        )

        if (!root.viewYear)
            goToToday()
        else
            generateMonthCells()
    }

    Component.onCompleted: updateToday()

    onDateFormatChanged: updateToday()
    onCustomFormatChanged: updateToday()
    onUsePersianDigitsChanged: updateToday()
    onShowLatinDateChanged: updateToday()
    onBilingualLayoutChanged: updateToday()
    onLatinDateFormatChanged: updateToday()
    onShowHolidaysChanged: {
        generateMonthCells()
        selectedEvents = eventsForDate(selectedYear, selectedMonth, selectedDay)
    }
    onShowImportantDaysChanged: {
        generateMonthCells()
        selectedEvents = eventsForDate(selectedYear, selectedMonth, selectedDay)
    }
    onCustomEventsChanged: {
        generateMonthCells()
        selectedEvents = eventsForDate(selectedYear, selectedMonth, selectedDay)
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.updateToday()
    }

    horizontalBarPill: Component {
        Row {
            spacing: root.showIcon ? Theme.spacingS : 0

            DIcon {
                visible: root.showIcon
                name: "calendar_month"
                size: root.iconSize
                color: Theme.primary
                anchors.verticalCenter: parent.verticalCenter
            }

            Column {
                spacing: 0
                anchors.verticalCenter: parent.verticalCenter

                StyledText {
                    text: root.showLatinDate
                          && root.bilingualLayout === "inline"
                          ? root.barDate + "  •  " + root.latinBarDate
                          : root.barDate
                    font.pixelSize: Theme.fontSizeMedium
                    font.family: root.fontFamily
                    font.weight: Font.Medium
                    color: Theme.surfaceText
                }

                StyledText {
                    visible: root.showLatinDate
                             && root.bilingualLayout === "below"
                    text: root.latinBarDate
                    font.pixelSize: Theme.fontSizeSmall
                    font.family: root.fontFamily
                    font.weight: Font.Normal
                    color: Theme.surfaceVariantText
                }
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: root.showIcon ? Theme.spacingXS : 0

            DIcon {
                visible: root.showIcon
                name: "calendar_month"
                size: root.iconSize
                color: Theme.primary
                anchors.horizontalCenter: parent.horizontalCenter
            }

            StyledText {
                text: root.localizeDigits(root.todayDay)
                font.pixelSize: Theme.fontSizeMedium
                font.family: root.fontFamily
                font.weight: Font.Bold
                color: Theme.surfaceText
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    popoutContent: Component {
        PopoutComponent {
            id: calendarPopout

            // Keep DMS's native close control, but render all visible
            // calendar text ourselves so the selected font applies everywhere.
            headerText: ""
            detailsText: ""
            showCloseButton: true

            Item {
                width: parent.width
                implicitHeight: root.popoutHeight
                                - calendarPopout.headerHeight
                                - calendarPopout.detailsHeight
                                - Theme.spacingXL

                Column {
                    anchors.fill: parent
                    spacing: Theme.spacingS

                    Column {
                        width: parent.width
                        spacing: 1

                        StyledText {
                            width: parent.width
                            text: root.persianMonths[root.viewMonth - 1]
                                  + " "
                                  + root.localizeDigits(root.viewYear)
                            font.family: root.fontFamily
                            font.pixelSize: Theme.fontSizeLarge
                            font.weight: Font.Bold
                            color: Theme.surfaceText
                            horizontalAlignment: Text.AlignHCenter
                        }

                        StyledText {
                            visible: root.showLatinDate
                            width: parent.width
                            text: root.latinMonths[root.viewMonth - 1]
                                  + " "
                                  + root.viewYear
                            font.family: root.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.surfaceVariantText
                            horizontalAlignment: Text.AlignHCenter
                        }

                        StyledText {
                            width: parent.width
                            text: CalendarData.sourceNote(root.viewYear)
                            font.family: root.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.surfaceVariantText
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                        }
                    }

                    Item {
                        width: parent.width
                        height: 42

                        Rectangle {
                            width: 38
                            height: 38
                            radius: 19
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            color: previousMouse.containsMouse
                                   ? Theme.surfaceContainerHighest
                                   : Theme.surfaceContainerHigh

                            DIcon {
                                anchors.centerIn: parent
                                name: "chevron_left"
                                size: 22
                                color: Theme.surfaceText
                            }

                            MouseArea {
                                id: previousMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.changeMonth(-1)
                            }
                        }

                        Rectangle {
                            width: todayText.implicitWidth + Theme.spacingL
                            height: 34
                            radius: 17
                            anchors.centerIn: parent
                            color: todayMouse.containsMouse
                                   ? Theme.surfaceContainerHighest
                                   : Theme.surfaceContainerHigh

                            StyledText {
                                id: todayText
                                anchors.centerIn: parent
                                text: "امروز"
                                font.family: root.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                font.weight: Font.Medium
                                color: Theme.primary
                            }

                            MouseArea {
                                id: todayMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.goToToday()
                            }
                        }

                        Rectangle {
                            width: 38
                            height: 38
                            radius: 19
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            color: nextMouse.containsMouse
                                   ? Theme.surfaceContainerHighest
                                   : Theme.surfaceContainerHigh

                            DIcon {
                                anchors.centerIn: parent
                                name: "chevron_right"
                                size: 22
                                color: Theme.surfaceText
                            }

                            MouseArea {
                                id: nextMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.changeMonth(1)
                            }
                        }
                    }

                    Grid {
                        width: parent.width
                        columns: 7
                        spacing: 2

                        Repeater {
                            model: root.gridWeekdays

                            Rectangle {
                                width: (parent.width - 12) / 7
                                height: 28
                                color: "transparent"

                                StyledText {
                                    anchors.centerIn: parent
                                    text: modelData
                                    font.family: root.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.weight: Font.Bold
                                    color: index === 6
                                           ? Theme.error
                                           : Theme.surfaceVariantText
                                }
                            }
                        }
                    }

                    Grid {
                        id: daysGrid
                        width: parent.width
                        columns: 7
                        spacing: 2

                        property real dayCellWidth: (width - 12) / 7

                        Repeater {
                            model: root.monthCells

                            Rectangle {
                                id: dayCell

                                property var cell: modelData
                                property bool selected:
                                    cell.year === root.selectedYear
                                    && cell.month === root.selectedMonth
                                    && cell.day === root.selectedDay
                                property bool friday:
                                    cell.weekdayIndex === 6
                                    && root.highlightFridays

                                width: daysGrid.dayCellWidth
                                height: 48
                                radius: 12
                                visible: cell.currentMonth || root.showAdjacentDays

                                color: {
                                    if (cell.today)
                                        return Theme.primary
                                    if (selected)
                                        return Theme.surfaceContainerHighest
                                    if (dayMouse.containsMouse)
                                        return Theme.surfaceContainerHigh
                                    return "transparent"
                                }

                                border.width: selected && !cell.today ? 2 : 0
                                border.color: Theme.primary

                                StyledText {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.verticalCenterOffset: -4
                                    text: root.localizeDigits(dayCell.cell.day)
                                    font.family: root.fontFamily
                                    font.pixelSize: Theme.fontSizeMedium
                                    font.weight: dayCell.cell.today
                                                 ? Font.Bold : Font.Medium
                                    color: {
                                        if (!dayCell.cell.currentMonth)
                                            return Theme.surfaceVariantText
                                        if (dayCell.cell.today)
                                            return Theme.onPrimary
                                        if (dayCell.cell.holiday || dayCell.friday)
                                            return Theme.error
                                        return Theme.surfaceText
                                    }
                                    opacity: dayCell.cell.currentMonth ? 1.0 : 0.45
                                }

                                Row {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 5
                                    spacing: 3

                                    Rectangle {
                                        visible: dayCell.cell.holiday
                                        width: 5
                                        height: 5
                                        radius: 2.5
                                        color: dayCell.cell.today
                                               ? Theme.onPrimary : Theme.error
                                    }

                                    Rectangle {
                                        visible: dayCell.cell.important
                                        width: 5
                                        height: 5
                                        radius: 2.5
                                        color: dayCell.cell.today
                                               ? Theme.onPrimary : Theme.primary
                                    }

                                    Rectangle {
                                        visible: dayCell.cell.custom
                                        width: 5
                                        height: 5
                                        radius: 2.5
                                        color: dayCell.cell.today
                                               ? Theme.onPrimary : Theme.primary
                                        border.width: 1
                                        border.color: Theme.surfaceText
                                    }
                                }

                                MouseArea {
                                    id: dayMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.selectDate(
                                        dayCell.cell.year,
                                        dayCell.cell.month,
                                        dayCell.cell.day,
                                        true
                                    )
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: Math.max(
                            112,
                            parent.height - 42 - 28 - (48 * 6) - (Theme.spacingS * 3)
                        )
                        radius: Theme.cornerRadius
                        color: Theme.surfaceContainerHigh

                        Column {
                            anchors.fill: parent
                            anchors.margins: Theme.spacingM
                            spacing: Theme.spacingS

                            StyledText {
                                width: parent.width
                                text: root.selectedDateText()
                                font.family: root.fontFamily
                                font.pixelSize: Theme.fontSizeMedium
                                font.weight: Font.Bold
                                color: Theme.surfaceText
                                horizontalAlignment: Text.AlignRight
                            }

                            StyledText {
                                visible: root.showLatinDate
                                width: parent.width
                                text: root.selectedLatinDateText()
                                font.family: root.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                color: Theme.surfaceVariantText
                                horizontalAlignment: Text.AlignRight
                            }

                            StyledText {
                                width: parent.width
                                text: "Gregorian: " + root.selectedGregorianText()
                                font.family: root.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                color: Theme.surfaceVariantText
                                horizontalAlignment: Text.AlignRight
                            }

                            StyledText {
                                visible: root.selectedEvents.length === 0
                                width: parent.width
                                text: "مناسبتی برای این روز ثبت نشده است"
                                font.family: root.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                color: Theme.surfaceVariantText
                                horizontalAlignment: Text.AlignRight
                            }

                            Repeater {
                                model: root.selectedEvents

                                Row {
                                    width: parent.width
                                    spacing: Theme.spacingS
                                    layoutDirection: Qt.RightToLeft

                                    Rectangle {
                                        width: 8
                                        height: 8
                                        radius: 4
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: modelData.type === "holiday"
                                               ? Theme.error : Theme.primary
                                    }

                                    StyledText {
                                        width: parent.width - 20
                                        text: modelData.title
                                        font.family: root.fontFamily
                                        font.pixelSize: Theme.fontSizeSmall
                                        color: modelData.type === "holiday"
                                               ? Theme.error : Theme.surfaceText
                                        horizontalAlignment: Text.AlignRight
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    popoutWidth: 520
    popoutHeight: 735
}
