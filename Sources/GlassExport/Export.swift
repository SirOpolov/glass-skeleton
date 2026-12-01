import SwiftUI
import UIKit
import GlassUI

/// A file name without characters that file systems reject, "Export" for an empty name.
public func fileName(_ text: String) -> String {
    let clean = text.map { "/\\:?*\"<>|".contains($0) ? "-" : String($0) }.joined().trimmingCharacters(in: .whitespacesAndNewlines)
    return clean.isEmpty ? "Export" : clean
}

/// Renders a view as a PNG file in the temporary folder at twice its size. Nil when rendering or writing fails.
@MainActor
public func renderPNG<V: View>(_ view: V, name: String) -> URL? {
    let renderer = ImageRenderer(content: view)
    renderer.scale = 2
    guard let data = renderer.uiImage?.pngData() else { return nil }
    let url = URL.temporaryDirectory.appending(path: fileName(name) + ".png")
    do {
        try data.write(to: url, options: [.atomic, .completeFileProtection])
    } catch {
        return nil
    }
    return url
}

/// Renders a view as a one page PDF in the temporary folder, the page as large as the view. Text and shapes stay
/// sharp at any zoom. Nil when the file cannot be created.
@MainActor
public func renderPDF<V: View>(_ view: V, name: String) -> URL? {
    let url = URL.temporaryDirectory.appending(path: fileName(name) + ".pdf")
    let renderer = ImageRenderer(content: view)
    var written = false
    renderer.render { size, draw in
        var box = CGRect(origin: .zero, size: size)
        guard let consumer = CGDataConsumer(url: url as CFURL), let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { return }
        context.beginPDFPage(nil)
        draw(context)
        context.endPDFPage()
        context.closePDF()
        written = true
    }
    return written ? url : nil
}

/// A printable page: white and light even in dark mode, as wide as A4, with a subtitle, a title, the content and a
/// footer that defaults to the date of the export.
public struct ReportPage<Content: View>: View {
    private let title: String
    private let subtitle: String
    private let footer: String?
    private let content: Content

    public init(title: String, subtitle: String = "", footer: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.footer = footer
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 4) {
                if !subtitle.isEmpty {
                    Text(verbatim: subtitle)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                Text(verbatim: title)
                    .font(.largeTitle.bold())
            }
            content
            Divider()
            Text(verbatim: footer ?? Date.now.formatted(Date.FormatStyle(date: .long, time: .omitted).locale(appLocale())))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(width: 595, alignment: .leading)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }
}

/// One line of a report: a name on the left and a value on the right with monospaced digits.
public struct ReportLine: View {
    private let name: String
    private let value: String

    public init(_ name: String, value: String) {
        self.name = name
        self.value = value
    }

    public var body: some View {
        HStack {
            Text(verbatim: name)
            Spacer()
            Text(verbatim: value)
                .monospacedDigit()
        }
        .font(.body)
    }
}

/// A sheet that renders a report once in the app language, shows a preview and shares it as PDF or PNG.
public struct ExportSheet<Report: View>: View {
    private let name: String
    private let report: Report
    @State private var format = "pdf"
    @State private var pdf: URL?
    @State private var png: URL?
    @State private var preview: UIImage?
    @State private var done = false

    public init(name: String, report: Report) {
        self.name = name
        self.report = report
    }

    public var body: some View {
        let file = format == "pdf" ? pdf : png
        NavigationStack {
            ScrollView {
                if let preview {
                    Image(uiImage: preview)
                        .resizable()
                        .scaledToFit()
                        .clipShape(.rect(cornerRadius: 8))
                        .shadow(color: .black.opacity(0.15), radius: 8, y: 2)
                        .padding()
                        .accessibilityLabel(Text(verbatim: name))
                } else if done {
                    ContentUnavailableView(glassText("Export failed"), systemImage: "exclamationmark.triangle", description: Text(verbatim: glassText("The file could not be created. Try again.")))
                } else {
                    ProgressView()
                        .padding(60)
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle(Text(verbatim: glassText("Export")))
            .navigationBarTitleDisplayMode(.inline)
            .doneButton()
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 12) {
                    Picker(glassText("Format"), selection: $format) {
                        Text(verbatim: "PDF").tag("pdf")
                        Text(verbatim: "PNG").tag("png")
                    }
                    .pickerStyle(.segmented)
                    if let file {
                        ShareLink(item: file) {
                            Label(glassText("Share"), systemImage: "square.and.arrow.up")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(.glassProminent)
                    }
                }
                .padding()
            }
            .sensoryFeedback(.selection, trigger: format)
            .task {
                render()
            }
        }
    }

    private func render() {
        let page = report.environment(\.locale, appLocale())
        pdf = renderPDF(page, name: name)
        png = renderPNG(page, name: name)
        preview = png.flatMap { UIImage(contentsOfFile: $0.path(percentEncoded: false)) }
        done = true
    }
}
