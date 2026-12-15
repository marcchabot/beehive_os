pragma ComponentBehavior: Bound

import QtQuick
import services
import common
import "../style"

// The month: today's number large beside its weekday and month, the weeks under them, a dot on a day with something
// written on it, and what comes next at the foot. The wheel, the arrows or the chevrons walk the months; a tap on the
// number, Enter or Home comes back to today.
Item {
    id: root

    activeFocusOnTab: true
    Keys.onLeftPressed: root.shift -= 1
    Keys.onUpPressed: root.shift -= 1
    Keys.onRightPressed: root.shift += 1
    Keys.onDownPressed: root.shift += 1
    Keys.onReturnPressed: root.shift = 0
    Keys.onSpacePressed: root.shift = 0
    Keys.onPressed: event => { if (event.key === Qt.Key_Home) root.shift = 0 }
    Accessible.role: Accessible.Grouping
    Accessible.name: Translation.locale.standaloneMonthName(root.first.getMonth(), Locale.LongFormat) + " " + root.first.getFullYear()

    property bool live: true
    property int shift: 0
    property real cell: NihilStyle.s(34)

    readonly property date now: DateTime.clock.date
    readonly property date first: new Date(root.now.getFullYear(), root.now.getMonth() + root.shift, 1)
    // The week starts where the desktop calendar's does.
    readonly property int startDay: Number(Config.options?.background?.widgets?.monthCalendar?.weekStart ?? 1) % 7
    readonly property int lead: (root.first.getDay() - root.startDay + 7) % 7
    readonly property int days: new Date(root.first.getFullYear(), root.first.getMonth() + 1, 0).getDate()
    readonly property int daysBefore: new Date(root.first.getFullYear(), root.first.getMonth(), 0).getDate()
    readonly property real cellWidth: Math.floor(root.width / 7)

    // Everything written down or synced, as times.
    readonly property var happenings: {
        const own = (Events.list ?? []).map(event => ({ title: event.title, at: new Date(event.dateTime).getTime() }))
        const synced = CalendarSync.enabled ? (CalendarSync.events ?? []).filter(event => !event.allDay)
            .map(event => ({ title: event.title ?? event.summary ?? "", at: new Date(event.startDate).getTime() })) : []
        return [...own, ...synced].filter(event => Number.isFinite(event.at))
    }
    // The days of the month on show that hold something.
    readonly property var marked: {
        const year = root.first.getFullYear(), month = root.first.getMonth()
        const days = {}
        for (const event of root.happenings) {
            const at = new Date(event.at)
            if (at.getFullYear() === year && at.getMonth() === month) days[at.getDate()] = true
        }
        return days
    }
    // The next thing on the calendar.
    readonly property var next: {
        const from = root.now.getTime()
        return root.happenings.filter(event => event.at >= from).sort((a, b) => a.at - b.at)[0] ?? null
    }
    function whenNext(at: real): string {
        const then = new Date(at)
        const time = Qt.formatTime(then, Config.options?.time?.format ?? "hh:mm")
        const start = new Date(root.now.getFullYear(), root.now.getMonth(), root.now.getDate()).getTime()
        const away = Math.floor((at - start) / 86400000)
        if (away === 0) return Translation.tr("Today at %1").arg(time)
        if (away === 1) return Translation.tr("Tomorrow at %1").arg(time)
        return then.toLocaleDateString(Translation.locale, "ddd d MMM") + ", " + time
    }

    onLiveChanged: if (!root.live) root.shift = 0

    implicitHeight: head.height + NihilStyle.s(10) + initials.height + NihilStyle.s(4) + root.cell * 6
        + (root.next ? NihilStyle.s(10) + coming.height : 0)

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.shift += event.angleDelta.y > 0 ? -1 : 1
    }

    // The number, the weekday and the month, and the ways to other months.
    Item {
        id: head
        width: parent.width
        height: NihilStyle.s(52)

        MouseArea {
            id: hero
            width: figure.width + names.width + NihilStyle.s(10)
            height: parent.height
            enabled: root.shift !== 0
            cursorShape: root.shift !== 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("Back to today")
            onClicked: root.shift = 0
            NFocusRing { shown: root.activeFocus; gap: NihilStyle.s(4); round: NihilStyle.radiusSmall }

            NDisplay {
                id: figure
                anchors.verticalCenter: parent.verticalCenter
                width: Math.ceil(implicitWidth)
                size: NihilStyle.s(46)
                font.weight: Font.ExtraLight
                text: root.shift === 0 ? root.now.getDate() : Translation.locale.standaloneMonthName(root.first.getMonth(), Locale.ShortFormat)
            }
            Column {
                id: names
                anchors.left: figure.right
                anchors.leftMargin: NihilStyle.s(10)
                anchors.verticalCenter: parent.verticalCenter
                NText {
                    text: root.shift === 0 ? Translation.locale.dayName(root.now.getDay(), Locale.LongFormat) : Translation.tr("Back to today")
                    font.pixelSize: NihilStyle.textSmall
                    font.weight: Font.Medium
                    color: root.shift === 0 ? NihilStyle.text : NihilStyle.accent
                }
                NText {
                    text: root.shift === 0 ? Translation.locale.standaloneMonthName(root.now.getMonth(), Locale.LongFormat) + " " + root.now.getFullYear()
                        : root.first.getFullYear()
                    font.pixelSize: NihilStyle.textSmall
                    color: NihilStyle.textSecondary
                }
            }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: NihilStyle.s(2)
            NButton {
                width: NihilStyle.s(30)
                height: width
                tone: "transparent"
                icon: "chevron_left"
                iconSize: NihilStyle.s(16)
                activeFocusOnTab: false
                Accessible.name: Translation.tr("Previous")
                onClicked: root.shift -= 1
            }
            NButton {
                width: NihilStyle.s(30)
                height: width
                tone: "transparent"
                icon: "chevron_right"
                iconSize: NihilStyle.s(16)
                activeFocusOnTab: false
                Accessible.name: Translation.tr("Next")
                onClicked: root.shift += 1
            }
        }
    }

    Row {
        id: initials
        x: Math.round((root.width - root.cellWidth * 7) / 2)
        y: head.height + NihilStyle.s(10)
        height: NihilStyle.s(16)
        Repeater {
            model: 7
            NText {
                id: initial
                required property int index
                width: root.cellWidth
                horizontalAlignment: Text.AlignHCenter
                text: Translation.locale.dayName((root.startDay + initial.index) % 7, Locale.ShortFormat).slice(0, 2)
                font.pixelSize: NihilStyle.textCaption
                color: NihilStyle.textTertiary
            }
        }
    }

    // Six weeks always, so the page keeps its height from month to month; the days around the month are faint.
    Grid {
        x: initials.x
        y: initials.y + initials.height + NihilStyle.s(4)
        columns: 7
        Repeater {
            model: 42
            Item {
                id: step

                required property int index
                readonly property int number: step.index - root.lead + 1
                readonly property bool inMonth: step.number >= 1 && step.number <= root.days
                readonly property int shown: step.number < 1 ? root.daysBefore + step.number : step.number > root.days ? step.number - root.days : step.number
                readonly property bool today: root.shift === 0 && step.number === root.now.getDate()
                readonly property bool rest: !Qt.locale().weekDays.includes((root.startDay + step.index) % 7)

                width: root.cellWidth
                height: root.cell

                Rectangle {
                    anchors.centerIn: parent
                    visible: step.today
                    width: Math.min(root.cell, root.cellWidth) - NihilStyle.s(4)
                    height: width
                    radius: width / 2
                    color: NihilStyle.accent
                }
                NText {
                    anchors.centerIn: parent
                    figures: true
                    text: step.shown
                    font.pixelSize: NihilStyle.textSmall
                    font.weight: step.today ? Font.DemiBold : Font.Normal
                    color: step.today ? NihilStyle.accentText : !step.inMonth ? Qt.alpha(NihilStyle.textTertiary, 0.55)
                        : step.rest ? NihilStyle.textSecondary : NihilStyle.text
                }
                Rectangle {
                    visible: step.inMonth && !step.today && root.marked[step.number] === true
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: NihilStyle.s(3)
                    width: NihilStyle.s(4)
                    height: width
                    radius: width / 2
                    color: NihilStyle.accent
                }
            }
        }
    }

    Rectangle {
        id: coming
        anchors.bottom: parent.bottom
        visible: root.next !== null
        width: parent.width
        height: NihilStyle.s(48)
        radius: NihilStyle.radiusSmall
        color: NihilStyle.fill

        Rectangle {
            x: NihilStyle.s(12)
            anchors.verticalCenter: parent.verticalCenter
            width: NihilStyle.s(3)
            height: NihilStyle.s(26)
            radius: width / 2
            color: NihilStyle.accent
        }
        Column {
            x: NihilStyle.s(24)
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - NihilStyle.s(12)
            NText {
                width: parent.width
                text: root.next?.title ?? ""
                font.pixelSize: NihilStyle.textSmall
                font.weight: Font.Medium
            }
            NText {
                width: parent.width
                text: root.next ? root.whenNext(root.next.at) : ""
                font.pixelSize: NihilStyle.textCaption
                color: NihilStyle.textSecondary
            }
        }
    }
}
