import PDFKit
import SwiftUI
import UniformTypeIdentifiers
import ZIPFoundation

struct CVFilePicker: UIViewControllerRepresentable {
    var onTextExtracted: (String, String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onTextExtracted: onTextExtracted)
    }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let types: [UTType] = [.pdf, UTType(filenameExtension: "docx")!]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_: UIDocumentPickerViewController, context _: Context) {}

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        var onTextExtracted: (String, String) -> Void

        init(onTextExtracted: @escaping (String, String) -> Void) {
            self.onTextExtracted = onTextExtracted
        }

        func documentPicker(_: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }

            let fileName = url.lastPathComponent // ✅ Dosya adı alındı
            let fileExtension = url.pathExtension.lowercased()

            if fileExtension == "pdf", let pdfDocument = PDFDocument(url: url) {
                var fullText = ""
                for pageIndex in 0 ..< pdfDocument.pageCount {
                    if let page = pdfDocument.page(at: pageIndex),
                       let text = page.string
                    {
                        fullText += text + "\n"
                    }
                }
                onTextExtracted(fullText, fileName) // ✅ Dosya ismini de dön
            } else if fileExtension == "docx" {
                extractTextFromDocx(url: url, fileName: fileName)
            } else {
                onTextExtracted("❌ Desteklenmeyen dosya formatı.", fileName)
            }
        }

        func extractTextFromDocx(url: URL, fileName: String) {
            guard let data = try? Data(contentsOf: url) else {
                onTextExtracted("❌ DOCX dosyası okunamadı.", fileName)
                return
            }

            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            do {
                try FileManager.default.createDirectory(at: tempURL, withIntermediateDirectories: true)
                try FileManager.default.unzipItem(at: url, to: tempURL)
                let documentXMLURL = tempURL.appendingPathComponent("word/document.xml")

                guard let xmlData = try? Data(contentsOf: documentXMLURL),
                      let xml = String(data: xmlData, encoding: .utf8)
                else {
                    onTextExtracted("❌ DOCX içeriği okunamadı.", fileName)
                    return
                }

                let text = xml
                    .replacingOccurrences(of: "<[^>]+>", with: "\n", options: .regularExpression)
                    .replacingOccurrences(of: "\n+", with: "\n", options: .regularExpression)
                onTextExtracted(text.trimmingCharacters(in: .whitespacesAndNewlines), fileName) // ✅ Dosya adı ile
            } catch {
                onTextExtracted("❌ DOCX çıkarma hatası: \(error.localizedDescription)", fileName)
            }
        }
    }
}
