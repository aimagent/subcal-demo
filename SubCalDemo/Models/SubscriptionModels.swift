//
//  SubscriptionModels.swift
//  SubCalDemo
//
//  Subscription calendar domain models & realistic monthly data matching the reference interaction.
//

import Foundation
import SwiftUI

enum SubscriptionService: String, CaseIterable, Identifiable, Sendable {
    case notion
    case googleOne
    case spotify
    case figma
    case dropbox
    case netflix

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .notion: return "Notion"
        case .googleOne: return "Google One"
        case .spotify: return "Spotify"
        case .figma: return "Figma"
        case .dropbox: return "Dropbox"
        case .netflix: return "Netflix"
        }
    }

    var defaultDayOfMonth: Int {
        switch self {
        case .notion: return 2
        case .googleOne: return 6
        case .spotify: return 18
        case .figma: return 21
        case .dropbox: return 24
        case .netflix: return 28
        }
    }

    var monthlyPrice: Double {
        switch self {
        case .notion: return 12.00
        case .googleOne: return 2.99
        case .spotify: return 12.99
        case .figma: return 16.00
        case .dropbox: return 11.99
        case .netflix: return 17.99
        }
    }
}

struct SubscriptionCharge: Identifiable, Equatable, Sendable {
    let service: SubscriptionService
    let year: Int
    let month: Int
    let day: Int
    let price: Double
    let isPaid: Bool
    let subtitle: String

    var id: String { "\(year)-\(month)-\(day)-\(service.rawValue)" }
}

struct CalendarDayCell: Identifiable, Equatable, Sendable {
    let id: String
    let day: Int
    let isInCurrentMonth: Bool
    let isToday: Bool
    let charge: SubscriptionCharge?
}

enum SubscriptionSortOrder: String, CaseIterable, Sendable {
    case byDate = "By date"
    case byPrice = "By price"
}

struct SubscriptionMonthPage: Identifiable, Equatable, Sendable {
    let year: Int
    let month: Int // 1...12
    let monthName: String
    let subtitle: String
    let todayDay: Int?
    let cells: [CalendarDayCell]
    let upcomingCharges: [SubscriptionCharge]

    var id: String { "\(year)-\(month)" }

    var totalAmount: Double {
        upcomingCharges.reduce(0) { $0 + $1.price }
    }

    func sortedUpcoming(by order: SubscriptionSortOrder) -> [SubscriptionCharge] {
        switch order {
        case .byDate:
            return upcomingCharges.sorted { $0.day < $1.day }
        case .byPrice:
            return upcomingCharges.sorted {
                if $0.price != $1.price { return $0.price > $1.price }
                return $0.day < $1.day
            }
        }
    }
}

enum SubscriptionCalendarData {
    /// Reference "today" date matching the video: Thursday, Dec 17, 2026.
    static let referenceYear = 2026
    static let referenceMonth = 12
    static let referenceDay = 17

    static let months: [SubscriptionMonthPage] = [
        buildMonth(year: 2026, month: 11),
        buildMonth(year: 2026, month: 12),
        buildMonth(year: 2027, month: 1),
        buildMonth(year: 2027, month: 2),
        buildMonth(year: 2027, month: 3)
    ]

    static let initialIndex = 1 // December 2026

    static func buildMonth(year: Int, month: Int) -> SubscriptionMonthPage {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2 // Monday
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current

        let firstOfMonth = calendar.date(from: DateComponents(year: year, month: month, day: 1))!
        let daysInMonth = calendar.range(of: .day, in: .month, for: firstOfMonth)!.count

        // Convert Gregorian weekday (Sun=1, Mon=2...Sat=7) into Monday-first offset (Mon=0...Sun=6).
        let rawWeekday = calendar.component(.weekday, from: firstOfMonth)
        let leadingOffset = (rawWeekday + 5) % 7

        let previousMonthDate = calendar.date(byAdding: .month, value: -1, to: firstOfMonth)!
        let daysInPrevMonth = calendar.range(of: .day, in: .month, for: previousMonthDate)!.count

        let isCurrentMonth = (year == referenceYear && month == referenceMonth)
        let isPastMonth = (year < referenceYear) || (year == referenceYear && month < referenceMonth)
        let todayDay: Int? = isCurrentMonth ? referenceDay : nil

        let monthFormatter = DateFormatter()
        monthFormatter.locale = Locale(identifier: "en_US_POSIX")
        monthFormatter.timeZone = calendar.timeZone
        monthFormatter.dateFormat = "MMMM"
        let monthName = monthFormatter.string(from: firstOfMonth)

        let shortMonthFormatter = DateFormatter()
        shortMonthFormatter.locale = Locale(identifier: "en_US_POSIX")
        shortMonthFormatter.timeZone = calendar.timeZone
        shortMonthFormatter.dateFormat = "MMM"
        let shortMonth = shortMonthFormatter.string(from: firstOfMonth)

        let weekdayFormatter = DateFormatter()
        weekdayFormatter.locale = Locale(identifier: "en_US_POSIX")
        weekdayFormatter.timeZone = calendar.timeZone
        weekdayFormatter.dateFormat = "EEEE"

        var chargesByDay: [Int: SubscriptionCharge] = [:]
        var upcoming: [SubscriptionCharge] = []

        for service in SubscriptionService.allCases {
            let day = min(service.defaultDayOfMonth, daysInMonth)
            let isPaid = isPastMonth || (isCurrentMonth && day < referenceDay)
            let chargeDate = calendar.date(from: DateComponents(year: year, month: month, day: day))!
            let weekdayName = weekdayFormatter.string(from: chargeDate)

            let subtitleText: String
            if isCurrentMonth && day == referenceDay + 1 {
                subtitleText = "Tomorrow, \(shortMonth) \(day)"
            } else {
                subtitleText = "\(weekdayName), \(shortMonth) \(day)"
            }

            let charge = SubscriptionCharge(
                service: service,
                year: year,
                month: month,
                day: day,
                price: service.monthlyPrice,
                isPaid: isPaid,
                subtitle: subtitleText
            )
            chargesByDay[day] = charge
            if !isPaid {
                upcoming.append(charge)
            }
        }

        // Always render 35 cells (5 rows) or 42 cells (6 rows) so the grid fits every month cleanly.
        let totalUsed = leadingOffset + daysInMonth
        let totalCells = totalUsed <= 35 ? 35 : 42

        var cells: [CalendarDayCell] = []
        cells.reserveCapacity(totalCells)

        for idx in 0..<totalCells {
            if idx < leadingOffset {
                let dayNum = daysInPrevMonth - leadingOffset + idx + 1
                cells.append(CalendarDayCell(
                    id: "\(year)-\(month)-prev-\(dayNum)",
                    day: dayNum,
                    isInCurrentMonth: false,
                    isToday: false,
                    charge: nil
                ))
            } else if idx < leadingOffset + daysInMonth {
                let dayNum = idx - leadingOffset + 1
                cells.append(CalendarDayCell(
                    id: "\(year)-\(month)-cur-\(dayNum)",
                    day: dayNum,
                    isInCurrentMonth: true,
                    isToday: todayDay == dayNum,
                    charge: chargesByDay[dayNum]
                ))
            } else {
                let dayNum = idx - (leadingOffset + daysInMonth) + 1
                cells.append(CalendarDayCell(
                    id: "\(year)-\(month)-next-\(dayNum)",
                    day: dayNum,
                    isInCurrentMonth: false,
                    isToday: false,
                    charge: nil
                ))
            }
        }

        let summarySubtitle: String
        if isCurrentMonth {
            summarySubtitle = "Remaining this month"
        } else if isPastMonth {
            summarySubtitle = "Paid in \(monthName)"
        } else {
            summarySubtitle = "Due in \(monthName)"
        }

        return SubscriptionMonthPage(
            year: year,
            month: month,
            monthName: monthName,
            subtitle: summarySubtitle,
            todayDay: todayDay,
            cells: cells,
            upcomingCharges: upcoming
        )
    }
}
