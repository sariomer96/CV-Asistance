import SwiftUI
import PDFKit
import UniformTypeIdentifiers
import ZIPFoundation

struct CVFilePicker: UIViewControllerRepresentable {
    var onTextExtracted: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onTextExtracted: onTextExtracted)
    }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let types: [UTType] = [.pdf, UTType(filenameExtension: "docx")!]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        var onTextExtracted: (String) -> Void

        init(onTextExtracted: @escaping (String) -> Void) {
            self.onTextExtracted = onTextExtracted
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }

            let fileExtension = url.pathExtension.lowercased()

            if fileExtension == "pdf", let pdfDocument = PDFDocument(url: url) {
                var fullText = ""
                for pageIndex in 0..<pdfDocument.pageCount {
                    if let page = pdfDocument.page(at: pageIndex),
                       let text = page.string {
                        fullText += text + "\n"
                    }
                }
                onTextExtracted(fullText)
            } else if fileExtension == "docx" {
                extractTextFromDocx(url: url)
            } else {
                onTextExtracted("❌ Desteklenmeyen dosya formatı.")
            }
        }

        func extractTextFromDocx(url: URL) {
            guard let data = try? Data(contentsOf: url) else {
                onTextExtracted("❌ DOCX dosyası okunamadı.")
                return
            }

            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            do {
                try FileManager.default.createDirectory(at: tempURL, withIntermediateDirectories: true)
                try FileManager.default.unzipItem(at: url, to: tempURL)
                let documentXMLURL = tempURL.appendingPathComponent("word/document.xml")

                guard let xmlData = try? Data(contentsOf: documentXMLURL),
                      let xml = String(data: xmlData, encoding: .utf8) else {
                    onTextExtracted("❌ DOCX içeriği okunamadı.")
                    return
                }

                let text = xml
                    .replacingOccurrences(of: "<[^>]+>", with: "\n", options: .regularExpression)
                    .replacingOccurrences(of: "\n+", with: "\n", options: .regularExpression)
                onTextExtracted(text.trimmingCharacters(in: .whitespacesAndNewlines))
            } catch {
                onTextExtracted("❌ DOCX çıkarma hatası: \(error.localizedDescription)")
            }
        }
    }
}
