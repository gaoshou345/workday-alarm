import SwiftUI

struct SoundPickerView: View {
    @Binding var soundID: String

    var body: some View {
        List {
            ForEach(AlarmSound.all) { sound in
                Button {
                    soundID = sound.id
                } label: {
                    HStack {
                        Text(sound.name)
                            .foregroundStyle(.white)
                        Spacer()
                        if soundID == sound.id {
                            Image(systemName: "checkmark")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(ClockTheme.accent)
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ClockTheme.background.ignoresSafeArea())
        .navigationTitle("铃声")
        .navigationBarTitleDisplayMode(.inline)
    }
}
