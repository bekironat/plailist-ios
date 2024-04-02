//
//  DateOperations.swift
//  PlaiList
//
//  Created by Bekir AKIN on 2.04.2024.
//

import Foundation

class DateOperations {

    static let shared: DateOperations = {
        return DateOperations()
    }()
    let formatter: DateFormatter
    let apiFormatter: DateFormatter
    let shortFormatter: DateComponentsFormatter

    init() {
        apiFormatter = DateFormatter()
        apiFormatter.locale = Locale.current
        apiFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        apiFormatter.timeZone = TimeZone(identifier: "UTC")

        formatter = DateFormatter()
        formatter.locale = Locale.current
        var calendar = Calendar.current
        calendar.locale = Locale.current

        shortFormatter = DateComponentsFormatter()
        shortFormatter.allowedUnits = [.minute, .second ]
        shortFormatter.unitsStyle = .short
        shortFormatter.calendar = calendar
    }

    func hourOfDay(_ date: Date) -> Double {
        var calendar = Calendar.current
        calendar.locale = Locale.current
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return  Double(components.hour ?? 0) + Double(components.minute ?? 0) / 60
    }

    func weekday(_ date: Date) -> Int {
        var calendar = Calendar.current
        calendar.locale = Locale.current
        return calendar.component(.weekday, from: date)
    }

    func endOfDay(_ date: Date = Date()) -> Date {
        let next = Calendar.current.date(byAdding: .day, value: 1, to: date) ?? Date()
        let startOfNextDay = Calendar.current.startOfDay(for: next)
        return Calendar.current.date(byAdding: .hour, value: 6, to: startOfNextDay) ?? startOfNextDay
    }

    func startOfDay(_ date: Date = Date()) -> Date {
        let startOfDay = Calendar.current.startOfDay(for: date)
        return Calendar.current.date(byAdding: .hour, value: 6, to: startOfDay) ?? startOfDay
    }

    func stringToDate(_ value: String)-> Date {
        apiFormatter.date(from: value) ?? Date.distantPast
    }

    func stringToDateNullable(_ value: String?)-> Date? {
        guard let value = value else { return nil }
        return apiFormatter.date(from: value)
    }

    func hourOf(_ date: Date) -> String {
        let components = Calendar.current.dateComponents([ .hour, .minute], from: date)
        return "\(String(format: "%02d", components.hour ?? 0)):\(String(format: "%02d", components.minute ?? 0))"
    }

    func getTodayDate() -> String {
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    func entryTime(_ updateTime: Date) -> String {
        formatter.dateFormat = "dd.MM.yyyy - HH:mm"
        return formatter.string(from: updateTime)
    }

    var todayString: String {
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: Date()) ?? ""
    }
}
