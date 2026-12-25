import SwiftUI

struct AlarmEditView: View {
    @EnvironmentObject private var store: AlarmStore
    @Environment(\.dismiss) private var dismiss

    private let original: Alarm?
    @State private var draft: Alarm

    init(alarm: Alarm?) {
        self.original = alarm
        _draft = State(initialValue: alarm ?? Alarm(hour: 7, minute: 0))
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    DatePicker("时间", selection: timeBinding, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                }

                Section {
                    NavigationLink {
                        RepeatPickerView(rule: $draft.repeatRule)
                    } label: {
                        HStack {
                            Text("重复")
                            Spacer()
                            Text(draft.repeatRule.summary)
                                .foregroundStyle(ClockTheme.accent)
                        }
                    }

                    HStack {
                        Text("标签")
                        TextField("闹钟", text: $draft.label)
                            .multilineTextAlignment(.trailing)
                            .foregroundStyle(ClockTheme.secondaryText)
                    }

                    NavigationLink {
                        SoundPickerView(soundID: $draft.soundID)
                    } label: {
                        HStack {
                            Text("铃声")
                            Spacer()
                            Text(AlarmSound.name(for: draft.soundID))
                                .foregroundStyle(ClockTheme.accent)
                        }
                    }

                    Toggle("稍后提醒", isOn: $draft.snoozeEnabled)
                        .tint(ClockTheme.accent)
                }
            }
            .scrollContentBackground(.hidden)
            .background(ClockTheme.background.ignoresSafeArea())
            .navigationTitle(original == nil ? "添加闹钟" : "编辑闹钟")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.large])
    }

    private var timeBinding: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(
                    from: DateComponents(year: 2000, month: 1, day: 1, hour: draft.hour, minute: draft.minute)
                ) ?? Date()
            },
            set: { newDate in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                draft.hour = comps.hour ?? draft.hour
                draft.minute = comps.minute ?? draft.minute
            }
        )
    }

    private func save() {
        if original == nil {
            store.add(draft)
        } else {
            store.update(draft)
        }
        dismiss()
    }
}
