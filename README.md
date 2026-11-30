# ResumeAI Analyzer

An iOS app that analyzes a CV with AI, built with **SwiftUI**. Upload a PDF or Word CV and get a score with structured feedback. A chat lets you ask follow-up questions about the analysis.

[![Download on the App Store](https://img.shields.io/badge/App_Store-Download-0D96F6?logo=apple&logoColor=white)](https://apps.apple.com/us/app/resumeai-analyzer/id6751806014)

<!-- Add screenshots here, e.g.:
<div align="center"> <img src="SCREENSHOT_URL_1" width="230"/> <img src="SCREENSHOT_URL_2" width="230"/> <img src="SCREENSHOT_URL_3" width="230"/> </div>
-->

## Features

- **PDF and DOCX import.** Text is extracted on the device: PDFs with PDFKit, Word files by reading the `.docx` archive with ZIPFoundation.
- **AI analysis.** The CV is analyzed by a Mistral model (Mistral Nemo, through the OpenRouter API). The result includes a score and feedback.
- **Score view.** A custom circular score indicator.
- **Chat.** Ask follow-up questions about your CV in a conversational interface.
- **Saved analyses.** Past analyses are stored on the device so you can open them again.

## Tech Stack

| Layer | Technologies |
|---|---|
| UI | SwiftUI, custom shapes (tab bar, score ring) |
| Architecture | MVVM |
| Concurrency | async/await, Swift `actor` (`ResumeAgent`) |
| Document parsing | PDFKit, ZIPFoundation (DOCX) |
| AI | Mistral Nemo via the OpenRouter Chat Completions API |
| Networking | URLSession, Codable |
| Storage | UserDefaults (Codable) |

## Project Structure

```
CV Asistance/
├── Actor/        # ResumeAgent: an actor that coordinates the analysis
├── Service/      # AIService: OpenRouter requests and score extraction
├── ViewModels/   # Resume, chat and saved analyses state
├── Views/        # Analysis, detail, chat, saved analyses, widgets
└── CVFilePicker.swift  # PDF / DOCX import and text extraction
```

## Getting Started

1. Clone the repository and open `CV Asistance.xcodeproj` in Xcode.
2. Create an `Environment.plist` file in the project root with your own OpenRouter API key:
   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
   <plist version="1.0">
   <dict>
       <key>OPENROUTER_API_KEY</key>
       <string>YOUR_KEY_HERE</string>
   </dict>
   </plist>
   ```
   This file is in `.gitignore`, so do not commit it.
3. Build and run. Swift Package Manager resolves ZIPFoundation automatically.
