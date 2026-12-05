import UIKit

/// Builds "The Book of <name>": every written story, by chapter, as a PDF to print or share.
enum BookPress {
    static func make(teller: String, stories: [Story]) -> URL? {
        let page = CGRect(x: 0, y: 0, width: 612, height: 792)
        let margin: CGFloat = 60
        let width = page.width - margin * 2
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let title = UIFont(name: "Georgia-Bold", size: 30) ?? .boldSystemFont(ofSize: 30)
        let head = UIFont(name: "Georgia-Bold", size: 18) ?? .boldSystemFont(ofSize: 18)
        let q = UIFont(name: "Georgia-Italic", size: 13) ?? .italicSystemFont(ofSize: 13)
        let body = UIFont(name: "Georgia", size: 12) ?? .systemFont(ofSize: 12)
        let ink = UIColor(red: 0.12, green: 0.14, blue: 0.24, alpha: 1)
        let amber = UIColor(red: 0.78, green: 0.46, blue: 0.16, alpha: 1)

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("The Book of \(teller).pdf")
        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                var y: CGFloat = 260
                y = draw("The Book of \(teller)", font: title, color: ink, at: y, margin: margin, width: width, center: true)
                y += 12
                _ = draw("Stories recorded with EchoMind", font: q, color: amber, at: y, margin: margin, width: width, center: true)

                for chapter in Interview.chapters {
                    let list = stories.filter { $0.questionKey.hasPrefix(chapter.id + ":") && !$0.text.isEmpty }
                        .sorted { $0.created < $1.created }
                    if list.isEmpty { continue }
                    ctx.beginPage()
                    y = margin
                    y = draw(chapter.title, font: head, color: amber, at: y, margin: margin, width: width, center: false)
                    y += 10
                    for s in list {
                        let question = Interview.question(for: s.questionKey) ?? ""
                        let needed = height(s.text, font: body, width: width) + 60
                        if y + min(needed, 200) > page.height - margin { ctx.beginPage(); y = margin }
                        y = draw(question, font: q, color: amber, at: y, margin: margin, width: width, center: false)
                        y += 6
                        for para in s.text.components(separatedBy: "\n") where !para.isEmpty {
                            if y + height(para, font: body, width: width) > page.height - margin { ctx.beginPage(); y = margin }
                            y = draw(para, font: body, color: ink, at: y, margin: margin, width: width, center: false)
                            y += 4
                        }
                        y += 18
                    }
                }
            }
            return url
        } catch {
            return nil
        }
    }

    private static func height(_ text: String, font: UIFont, width: CGFloat) -> CGFloat {
        let r = (text as NSString).boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                                options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil)
        return ceil(r.height)
    }

    private static func draw(_ text: String, font: UIFont, color: UIColor, at y: CGFloat, margin: CGFloat, width: CGFloat, center: Bool) -> CGFloat {
        let style = NSMutableParagraphStyle()
        style.alignment = center ? .center : .left
        style.lineSpacing = 3
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color, .paragraphStyle: style]
        let h = height(text, font: font, width: width) + 6
        (text as NSString).draw(in: CGRect(x: margin, y: y, width: width, height: h), withAttributes: attrs)
        return y + h
    }
}
