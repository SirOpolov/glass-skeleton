import SwiftUI
import GlassMail
import GlassUI

/// Sends a test mail over SMTP with the server typed in.
struct MailView: View {
    @AppStorage("smtpHost") private var host = ""
    @AppStorage("smtpPort") private var port = "465"
    @AppStorage("smtpLogin") private var login = ""
    @State private var password = ""
    @State private var to = ""
    @State private var subject = "glass-skeleton"
    @State private var text = ""
    @State private var sending = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ValueField("Server", text: $host, prompt: "smtp.example.com", keyboard: .URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    ValueField("Port", text: $port, prompt: "465", keyboard: .numberPad)
                    ValueField("Login", text: $login, prompt: "name@example.com", keyboard: .emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    LabeledContent("Password") {
                        SecureField("Password", text: $password)
                            .multilineTextAlignment(.trailing)
                    }
                } header: {
                    Text("SMTP")
                }
                Section {
                    ValueField("To", text: $to, prompt: "name@example.com", keyboard: .emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    ValueField("Subject", text: $subject)
                    TextField("Message", text: $text, axis: .vertical)
                        .lineLimit(4...)
                }
                Section {
                    Button {
                        Task {
                            await send()
                        }
                    } label: {
                        if sending {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Send Test Mail")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(sending || addresses(to).isEmpty || isBlank(host) || Int(port) == nil)
                }
            }
            .glassBackground()
            .navigationTitle("Mail")
            .scrollDismissesKeyboard(.interactively)
            .keyboardDismiss()
            .toast($message)
        }
    }

    private func send() async {
        sending = true
        defer { sending = false }
        let mail = OutgoingMail(from: login, to: addresses(to), subject: subject, body: text)
        do {
            let smtp = try await SMTP(host: host, port: Int(port) ?? 465, login: login, password: password)
            defer { smtp.close() }
            try await smtp.deliver(from: login, to: mail.recipients, message: mimeMessage(mail))
            message = tr("Mail sent")
        } catch {
            message = error.localizedDescription
        }
    }
}
