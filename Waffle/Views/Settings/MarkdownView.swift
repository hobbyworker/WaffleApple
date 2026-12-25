//
//  MarkdownView.swift
//  Waffle — Views / Settings
//
//  Minimal, dependency-free markdown renderer for the licenses sheet. `Text` styles
//  the inline runs of an `AttributedString` but ignores block-level
//  `presentationIntent`, so headings, code blocks and rules are laid out here.
//

import SwiftUI

struct MarkdownView: View {
    let markdown: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(parse().enumerated()), id: \.offset) { _, block in
                view(for: block)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Block model

    private enum Block {
        case heading(level: Int, text: String)
        case paragraph(AttributedString)
        case codeBlock(String)
        case rule
    }

    // MARK: - Parsing

    private func parse() -> [Block] {
        let lines = markdown.components(separatedBy: "\n")
        var result: [Block] = []
        var index = 0

        while index < lines.count {
            let line = lines[index]

            // Fenced code block. The language hint is ignored; no highlighting.
            if line.hasPrefix("```") {
                index += 1
                var code: [String] = []
                while index < lines.count, !lines[index].hasPrefix("```") {
                    code.append(lines[index])
                    index += 1
                }
                index += 1 // skip the closing fence (or end of file)
                result.append(.codeBlock(code.joined(separator: "\n")))
                continue
            }

            if line.hasPrefix("### ") {
                result.append(.heading(level: 3, text: String(line.dropFirst(4))))
                index += 1
                continue
            }
            if line.hasPrefix("## ") {
                result.append(.heading(level: 2, text: String(line.dropFirst(3))))
                index += 1
                continue
            }
            if line.hasPrefix("# ") {
                result.append(.heading(level: 1, text: String(line.dropFirst(2))))
                index += 1
                continue
            }

            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.count >= 3, trimmed.allSatisfy({ $0 == "-" }) {
                result.append(.rule)
                index += 1
                continue
            }

            if trimmed.isEmpty {
                index += 1
                continue
            }

            var paragraph: [String] = [line]
            index += 1
            while index < lines.count {
                let next = lines[index]
                let nextTrimmed = next.trimmingCharacters(in: .whitespaces)
                let isBlockStart = next.hasPrefix("## ") || next.hasPrefix("### ")
                    || next.hasPrefix("# ") || next.hasPrefix("```")
                    || (nextTrimmed.count >= 3 && nextTrimmed.allSatisfy { $0 == "-" })
                if nextTrimmed.isEmpty || isBlockStart { break }
                paragraph.append(next)
                index += 1
            }
            let joined = paragraph.joined(separator: " ")
            let attributed = (try? AttributedString(markdown: joined)) ?? AttributedString(joined)
            result.append(.paragraph(attributed))
        }

        return result
    }

    // MARK: - Rendering

    @ViewBuilder
    private func view(for block: Block) -> some View {
        switch block {
        case .heading(let level, let text):
            heading(level: level, text: text)
        case .paragraph(let attributed):
            Text(attributed)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
        case .codeBlock(let code):
            Text(verbatim: code)
                .font(.system(.caption, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(
                    // Not a background color: from macOS 27 those are all the window's own.
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(nsColor: .quaternarySystemFill))
                )
        case .rule:
            Divider()
        }
    }

    @ViewBuilder
    private func heading(level: Int, text: String) -> some View {
        switch level {
        case 1:
            Text(verbatim: text).font(.title.weight(.bold))
        case 2:
            Text(verbatim: text).font(.title2.weight(.semibold)).padding(.top, 6)
        case 3:
            Text(verbatim: text).font(.title3.weight(.semibold)).padding(.top, 4)
        default:
            Text(verbatim: text).font(.headline)
        }
    }
}
