import SwiftUI

struct AlarmListView: View {
    @EnvironmentObject private var store: AlarmStore
    @State private var editingAlarm: Alarm?
    @State private var isAddingAlarm = false
    @State private var now = Date()

    private let calculator = WorkdayCalculator()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if store.sorted.isEmpty {
                        Text("点右上角 ＋ 添加闹钟")
                            .font(.system(size: 15))
                            .foregroundStyle(ClockTheme.secondaryText)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 40)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    ForEach(store.sorted) { alarm in
                        AlarmRow(alarm: alarm)
                            .contentShape(Rectangle())
                            .onTapGesture { editingAlarm = alarm }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    store.delete(ids: [alarm.id])
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                            .listRowBackground(ClockTheme.background)
                            .listRowSeparatorTint(ClockTheme.separator)
                    }
                } footer: {
                    footer
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(ClockTheme.background.ignoresSafeArea())
            .navigationTitle("闹钟")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isAddingAlarm = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .accessibilityLabel("添加闹钟")
                }
            }
            .sheet(item: $editingAlarm) { alarm in
                AlarmEditView(alarm: alarm)
            }
            .sheet(isPresented: $isAddingAlarm) {
                AlarmEditView(alarm: nil)
            }
            .task {
                while !Task.isCancelled {
                    now = Date()
                    try? await Task.sleep(nanoseconds: 30_000_000_000)
                }
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            if store.notificationsDenied {
                Label(
                    "通知权限未开启，闹钟不会响。请到 设置 → 通知 → 大小周闹钟 中允许通知。",
                    systemImage: "exclamationmark.triangle.fill"
                )
                .foregroundStyle(.orange)
            }
            Text(todayStatusText)
            Text(weekStatusText)
        }
        .font(.system(size: 13))
        .foregroundStyle(ClockTheme.secondaryText)
        .padding(.top, 10)
    }

    private var todayStatusText: String {
        let day = CivilDay(date: now)
        let weekday = Alarm.weekdayName(day.calendarWeekday)
        return "今天 \(day.month)月\(day.day)日 \(weekday) · \(calculator.kind(of: day).displayName)"
    }

    private var weekStatusText: String {
        let day = CivilDay(date: now)
        let parity = calculator.parity(ofWeekContaining: day)
        let suffix = parity == .big ? "双休" : "单休（周六上班）"
        let years = HolidayData.coveredYears.map(String.init).joined(separator: "–")
        return "本周：\(parity.displayName)（\(suffix)） · 节假日数据 \(years)"
    }
}

private struct AlarmRow: View {
    @EnvironmentObject private var store: AlarmStore
    let alarm: Alarm

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text(alarm.timeText)
                    .font(.system(size: 46, weight: .regular))
                    .monospacedDigit()
                    .foregroundStyle(alarm.isEnabled ? Color.white : Color(white: 0.42))
                Text(alarm.subtitle)
                    .font(.system(size: 14))
                    .foregroundStyle(ClockTheme.secondaryText)
                    .lineLimit(1)
            }
            Spacer(minLength: 12)
            Toggle("", isOn: Binding(
                get: { alarm.isEnabled },
                set: { store.toggle(alarm, enabled: $0) }
            ))
            .labelsHidden()
            .tint(ClockTheme.accent)
        }
        .padding(.vertical, 4)
    }
}
