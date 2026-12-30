import Cocoa
import SwiftUI

enum RebootTarget: Int {
    case hyperOS = 1
    case fastboot = 2

    var title: String {
        switch self {
        case .hyperOS: return "HyperOS"
        case .fastboot: return "Fastboot"
        }
    }

    var message: String {
        switch self {
        case .hyperOS:
            return "Your Xiaomi Pad 6S Pro will restart directly into HyperOS (kern.unixnu_reboot_target=1)."
        case .fastboot:
            return "Your Xiaomi Pad 6S Pro will restart directly into Fastboot mode (kern.unixnu_reboot_target=2)."
        }
    }
}

final class RebootController: ObservableObject {
    @Published var errorMessage: String?
    @Published var isBusy = false

    func trigger(_ target: RebootTarget) {
        let alert = NSAlert()
        alert.messageText = "Reboot to \(target.title)?"
        alert.informativeText = target.message
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Reboot")
        alert.addButton(withTitle: "Cancel")

        guard alert.runModal() == .alertFirstButtonReturn else { return }

        isBusy = true
        errorMessage = nil

        DispatchQueue.global(qos: .userInitiated).async {
            let cmd = "/usr/sbin/sysctl -w kern.unixnu_reboot_target=\(target.rawValue)"
            let script = "do shell script \"\(cmd)\" with administrator privileges"
            var errorInfo: NSDictionary?
            let appleScript = NSAppleScript(source: script)
            let result = appleScript?.executeAndReturnError(&errorInfo)

            DispatchQueue.main.async {
                self.isBusy = false
                if result == nil, let err = errorInfo {
                    let msg = (err[NSAppleScript.errorMessage] as? String) ?? "Failed to execute sysctl."
                    if !msg.lowercased().contains("canceled") && !msg.lowercased().contains("cancelled") {
                        self.errorMessage = msg
                    }
                }
            }
        }
    }
}

struct ContentView: View {
    @StateObject private var controller = RebootController()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.08, green: 0.09, blue: 0.13), Color(red: 0.12, green: 0.14, blue: 0.20)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Center: HyperOS primary button
            VStack(spacing: 14) {
                Button {
                    controller.trigger(.hyperOS)
                } label: {
                    VStack(spacing: 10) {
                        Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                            .font(.system(size: 56, weight: .medium))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 0.30, green: 0.68, blue: 1.0), Color(red: 0.16, green: 0.45, blue: 0.96)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        Text("HyperOS")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(width: 180, height: 148)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Color.white.opacity(0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color.white.opacity(0.16), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .disabled(controller.isBusy)

                if let err = controller.errorMessage {
                    Text(err)
                        .font(.system(size: 11))
                        .foregroundColor(.orange)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 260)
                }
            }

            // Lower-right corner: very small Fastboot icon button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        controller.trigger(.fastboot)
                    } label: {
                        Image(systemName: "terminal.fill")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color.white.opacity(0.65))
                            .frame(width: 28, height: 28)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(0.08))
                            )
                    }
                    .buttonStyle(.plain)
                    .help("Reboot to Fastboot")
                    .disabled(controller.isBusy)
                    .padding(.trailing, 14)
                    .padding(.bottom, 12)
                }
            }
        }
        .frame(width: 340, height: 240)
    }
}

@main
struct ShengMultiBootApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowResizability(.contentSize)
    }
}
