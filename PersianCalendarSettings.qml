import QtQuick
import qs.Common
import qs.Modules.Plugins
import qs.Widgets

PluginSettings {
    id: root
    pluginId: "persianCalendar"

    StyledText {
        width: parent.width
        text: "Persian Calendar Pro"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "Configure the bilingual DankBar date and full Jalali calendar popout."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    SelectionSetting {
        id: formatSetting
        settingKey: "dateFormat"
        label: "Bar date format"
        description: "Choose how the date appears in DankBar."
        options: [
            { label: "Full — دوشنبه ۱۲ مرداد ۱۴۰۵", value: "full" },
            { label: "No weekday — ۱۲ مرداد ۱۴۰۵", value: "withoutWeekday" },
            { label: "Short — ۱۲ مرداد", value: "short" },
            { label: "Numeric — ۱۴۰۵/۰۵/۱۲", value: "numeric" },
            { label: "Custom", value: "custom" }
        ]
        defaultValue: "full"
    }

    StringSetting {
        visible: formatSetting.value === "custom"
        settingKey: "customFormat"
        label: "Custom date format"
        description: "Tokens: {weekday}, {day}, {day2}, {month}, {monthNumber}, {month2}, {year}"
        placeholder: "{weekday} {day} {month} {year}"
        defaultValue: "{weekday} {day} {month} {year}"
    }

    ToggleSetting {
        settingKey: "usePersianDigits"
        label: "Persian digits"
        description: "Use ۰۱۲۳ instead of 0123."
        defaultValue: true
    }


    ToggleSetting {
        settingKey: "showLatinDate"
        label: "Second language"
        description: "Show a Latin transliteration such as 12 Mordad."
        defaultValue: true
    }

    SelectionSetting {
        settingKey: "bilingualLayout"
        label: "Two-language layout"
        description: "Place the Latin date below or beside the Persian date."
        options: [
            { label: "Second line", value: "below" },
            { label: "Inline", value: "inline" }
        ]
        defaultValue: "below"
    }

    SelectionSetting {
        settingKey: "latinDateFormat"
        label: "Latin date format"
        description: "Choose the format of the secondary transliterated date."
        options: [
            { label: "Short — 12 Mordad", value: "short" },
            { label: "Full — Doshanbeh 12 Mordad 1405", value: "full" },
            { label: "No weekday — 12 Mordad 1405", value: "withoutWeekday" },
            { label: "Numeric — 1405/05/12", value: "numeric" }
        ]
        defaultValue: "short"
    }

    ToggleSetting {
        settingKey: "showIcon"
        label: "Show calendar icon"
        description: "Display a calendar icon beside the bar date."
        defaultValue: true
    }

    StringSetting {
        settingKey: "fontFamily"
        label: "Persian font"
        description: "Installed font name, such as Vazirmatn or Noto Sans Arabic."
        placeholder: "Vazirmatn"
        defaultValue: "Vazirmatn"
    }

    ToggleSetting {
        settingKey: "showHolidays"
        label: "Official holidays"
        description: "Show official Iranian holidays for 1405."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "showImportantDays"
        label: "Important occasions"
        description: "Show selected national, cultural, and professional occasions."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "highlightFridays"
        label: "Highlight Fridays"
        description: "Display Friday dates in the holiday color."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "showAdjacentDays"
        label: "Adjacent month days"
        description: "Show faded days from the previous and next month."
        defaultValue: true
    }

    StringSetting {
        settingKey: "customEvents"
        label: "Personal events"
        description: "Separate entries with ; and use YEAR/MONTH/DAY|TITLE — example: 1405/05/12|مناسبت شخصی"
        placeholder: "1405/05/12|مناسبت شخصی;1405/07/20|تولد"
        defaultValue: ""
    }

    StyledText {
        width: parent.width
        text: "The bundled religious-holiday dates are year-specific for 1405. You can edit CalendarData.js to add complete data for another year."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }
}
