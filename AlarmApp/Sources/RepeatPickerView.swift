import SwiftUI

struct RepeatPickerView: View {
    @Binding var rule: RepeatRule

    private let weekdayOrder = [2, 3, 4, 5, 6, 7, 1] // Mon ... Sun

    var body: some View {
        List {
            Section {
                optionRow(
                    title: "仅工作日",
                    subtitle: "按大小周自动判断，法定节假日休息、调休上班日照常响",
                    selected: rule.kind == .workdays
                ) {
                    rule = .workdays
                }
                optionRow(title: "每天", subtitle: nil, selected: rule.kind == .everyday) {
                    rule = .everyday
                }
                optionRow(title: "自定义", subtitle: nil, selected: rule.kind == .custom) {
                    if rule.kind != .custom {
                        rule = .custom([2, 3, 4, 5, 6])
                    }
                }
            } footer: {
                Text("大小周：2026年12月14日这一周（周一至周日）为大周。某一周内只要有法定节假日或调休上班日，这一周就不参与大小周轮流，大小周自动顺延到下一周。")
            }

            if rule.kind == .custom {
                Section {
                    ForEach(weekdayOrder, id: \.self) { weekday in
                        Toggle(Alarm.weekdayName(weekday), isOn: Binding(
                            get: { rule.weekdays.contains(weekday) },
                            set: { isOn in
                                if isOn {
                                    rule.weekdays.insert(weekday)
                                } else {
                                    rule.weekdays.remove(weekday)
                                }
                            }
                        ))
                        .tint(ClockTheme.accent)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ClockTheme.background.ignoresSafeArea())
        .navigationTitle("重复")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func optionRow(
        title: String,
        subtitle: String?,
        selected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .foregroundStyle(.white)
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(ClockTheme.secondaryText)
                    }
                }
                Spacer()
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(ClockTheme.accent)
                }
            }
        }
    }
}
