// Just Say It – Stefano Roman Gunness · MIT License
import SwiftUI

/// The founder story, read from the same assets/story.txt the README is checked against.
struct Story {
    struct Step: Hashable { let number, headline, body, tagline: String }
    let title, subtitle, callToAction: String
    let steps: [Step]

    /// Line 1 title, line 2 subtitle, then "n|headline|body|tagline" steps, last line call to action.
    static func parse(_ text: String) -> Story? {
        let lines = text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard lines.count >= 4 else { return nil }
        let steps = lines.dropFirst(2).dropLast().compactMap { line -> Step? in
            let f = line.components(separatedBy: "|")
            return f.count == 4 ? Step(number: f[0], headline: f[1], body: f[2], tagline: f[3]) : nil
        }
        guard steps.count == lines.count - 3 else { return nil }
        return Story(title: lines[0], subtitle: lines[1], callToAction: lines[lines.count - 1], steps: steps)
    }

    static let bundled: Story? = Bundle.main.url(forResource: "story", withExtension: "txt")
        .flatMap { try? String(contentsOf: $0, encoding: .utf8) }.flatMap(parse)
}

struct StoryCard: View {
    let story: Story
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(story.title.uppercased()).font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(BrandStyle.cyan)
                Text(story.subtitle).font(.title3.weight(.semibold))
            }
            ForEach(story.steps, id: \.self) { step in
                HStack(alignment: .top, spacing: 14) {
                    Text(step.number).font(.system(.title3, design: .rounded).weight(.bold)).foregroundStyle(BrandStyle.pink)
                        .frame(width: 34, height: 34).background(BrandStyle.editor, in: Circle())
                        .overlay(Circle().strokeBorder(BrandStyle.border.opacity(0.6))).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(step.headline).font(.headline)
                        Text(step.body).foregroundStyle(BrandStyle.muted).fixedSize(horizontal: false, vertical: true)
                        Text(step.tagline).font(.callout.weight(.semibold)).foregroundStyle(BrandStyle.cyan)
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Step \(step.number): \(step.headline). \(step.body) \(step.tagline)")
            }
            Rectangle().fill(BrandStyle.spectrum).frame(height: 2).accessibilityHidden(true)
            Text(story.callToAction).font(.callout.weight(.medium))
        }
        .padding(22).frame(maxWidth: .infinity, alignment: .leading).modifier(BrandPanel(radius: 18))
    }
}
