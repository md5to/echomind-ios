import Foundation

/// The interview: chapters of a life, each with original, open-ended questions.
/// Pure Swift (no UI) so scripts/CoreTests can check it on any machine.
struct Chapter: Identifiable, Hashable {
    let id: String
    let title: String
    let line: String
    let symbol: String
    let questions: [String]
}

enum Interview {
    /// Chapters open on the free plan.
    static let freeChapters: Set<String> = ["roots", "home", "lessons"]
    /// Questions open per free chapter.
    static let freePerChapter = 4

    static let chapters: [Chapter] = [
        Chapter(id: "roots", title: "Roots", line: "Where you come from", symbol: "leaf", questions: [
            "What is the earliest thing you can remember?",
            "Describe the house or street where you grew up. What did it smell like?",
            "Who were your grandparents, and what do you know about their lives?",
            "What did your parents do for work, and how did it shape your family?",
            "What was a typical Sunday like when you were a child?",
            "Which family story was told so often that everyone knew it by heart?",
            "What food reminds you most of your childhood, and who made it?",
            "What were you afraid of as a child, and what made you feel safe?",
            "Which holiday or celebration do you remember most clearly?",
            "What language, songs or sayings did you hear at home growing up?",
            "Who was your best friend as a child, and what did you do together?",
            "What toy, book or object did you treasure most?",
            "Tell the story of a time you got into trouble as a kid.",
            "What did you want to be when you grew up?",
            "If you could walk back into one day from your childhood, which would it be?"
        ]),
        Chapter(id: "school", title: "School Days", line: "Learning and growing up", symbol: "book.closed", questions: [
            "What was your first school like, and how did you get there each day?",
            "Which teacher changed the way you saw yourself?",
            "What subject came easily to you, and which one never did?",
            "Describe your group of friends as a teenager.",
            "What music, clothes or trends defined your teenage years?",
            "What was the bravest thing you did before you turned eighteen?",
            "Tell me about your first job or the first money you earned.",
            "What rule did you break, and was it worth it?",
            "What did you and your parents disagree about most?",
            "Which event in the news do you remember from those years?",
            "What was graduation, or leaving school, like for you?",
            "What is something you learned outside of a classroom that stuck with you?",
            "Who did you look up to, and why?",
            "What would you tell your sixteen-year-old self today?",
            "What moment made you feel grown up for the first time?"
        ]),
        Chapter(id: "love", title: "Love", line: "The people you chose", symbol: "heart", questions: [
            "Tell the story of your first crush.",
            "How did you meet the most important person in your life?",
            "What was your first date together like?",
            "When did you know this relationship was different?",
            "Describe your wedding, commitment, or the day you decided to build a life together.",
            "What has a long relationship taught you that nobody warned you about?",
            "Tell me about a hard season you came through together.",
            "What small habit of theirs do you love most?",
            "What is the funniest thing that has happened between you two?",
            "Which friend has been with you through the most chapters of your life?",
            "Who did you lose touch with, and what would you say to them now?",
            "What does being a good partner mean to you?",
            "Is there a love letter, song or gift you still remember word for word?",
            "What do you hope the people you love remember about how you loved them?",
            "What advice would you give someone about to marry or commit?"
        ]),
        Chapter(id: "home", title: "Family", line: "The family you raised or found", symbol: "house", questions: [
            "What was the day you became a parent, aunt, uncle, or caregiver like?",
            "What were your children like when they were small?",
            "Which family tradition did you start yourself?",
            "What was the hardest part of raising a family?",
            "Tell a story about one of your children that still makes you laugh.",
            "What values did you most want to pass on?",
            "What did you do differently from your own parents?",
            "Describe a family trip you will never forget.",
            "What did dinner time look like in your home?",
            "What do you wish you had said more often to your family?",
            "Which family recipe should never be lost? Walk through it.",
            "How did your family get through a difficult time?",
            "What makes you most proud of the people you raised or helped raise?",
            "What is something your family doesn't know about you yet?",
            "What do you hope your grandchildren will know about where they come from?"
        ]),
        Chapter(id: "work", title: "Work", line: "What you built", symbol: "hammer", questions: [
            "What jobs have you had over your life? Start with the first.",
            "What work were you proudest of?",
            "Who was the best boss or mentor you ever had?",
            "Tell me about a mistake at work that taught you something.",
            "What did a normal workday look like at your busiest time?",
            "Did you ever take a big risk with your career? What happened?",
            "What skill took you the longest to master?",
            "How did work change from when you started to when you stopped?",
            "Who were the coworkers you remember best?",
            "What did you do with your first real paycheck?",
            "What would you have done for work if money did not matter?",
            "How did you balance work and family, honestly?",
            "What did you learn about money that you wish you knew earlier?",
            "What was retirement, or slowing down, like for you?",
            "What advice would you give someone starting in your line of work?"
        ]),
        Chapter(id: "places", title: "Places", line: "Where life took you", symbol: "map", questions: [
            "Which places have you called home, in order?",
            "Why did you move the first time you left home?",
            "What is the farthest you have ever traveled?",
            "Describe a place that took your breath away.",
            "Tell me about a trip where everything went wrong.",
            "Which city or town feels most like you?",
            "Where were you during a moment in history everyone remembers?",
            "What neighborhood shop, diner or park do you still miss?",
            "If you could live anywhere for one year, where would it be?",
            "What did you learn from a place very different from where you grew up?",
            "Describe the view from a window you looked out of for many years.",
            "What is a place you always meant to visit but never did?",
            "Which journey changed your mind about something?",
            "What do you love most about where you live now?",
            "If someone visited your hometown, what should they see first?"
        ]),
        Chapter(id: "faith", title: "Beliefs", line: "What you hold onto", symbol: "sparkles", questions: [
            "What do you believe in most deeply?",
            "How did your beliefs change as you got older?",
            "Who taught you right from wrong?",
            "What gives your life meaning on an ordinary day?",
            "Was there a moment when you felt truly at peace?",
            "What do you do when life feels heavy?",
            "What are you most grateful for right now?",
            "What is a promise you kept, even when it was hard?",
            "Which book, song or saying has guided you?",
            "What do you think happens after we're gone, if you want to share?",
            "How do you want to be remembered?",
            "What injustice moved you to act?",
            "When did you forgive someone, and how did it change you?",
            "What tradition helps you feel connected to something bigger?",
            "What do you hope never changes about the world?"
        ]),
        Chapter(id: "lessons", title: "Lessons", line: "What you'd pass on", symbol: "lightbulb", questions: [
            "What is the best advice anyone ever gave you?",
            "What do you know now that took you decades to learn?",
            "What is one mistake you hope others don't repeat?",
            "What does a good life look like to you?",
            "What are you still curious about?",
            "What is the kindest thing someone has done for you?",
            "What is the kindest thing you have done for someone else?",
            "When did you feel the happiest you have ever been?",
            "What is a risk you are glad you took?",
            "What would you do with one more perfect day?",
            "What do you want the youngest person in your family to know?",
            "What made you laugh the hardest in your whole life?",
            "If your life were a book, what would this chapter be called?",
            "What are you proud of that nobody ever thanked you for?",
            "Say something to someone who will hear this many years from now."
        ])
    ]

    static var questionCount: Int { chapters.reduce(0) { $0 + $1.questions.count } }

    static func chapter(_ id: String) -> Chapter? { chapters.first { $0.id == id } }

    /// Stable key for a question: "chapterId:index".
    static func key(_ chapter: String, _ index: Int) -> String { "\(chapter):\(index)" }

    static func question(for key: String) -> String? {
        let parts = key.split(separator: ":")
        guard parts.count == 2, let i = Int(parts[1]), let c = chapter(String(parts[0])), i >= 0, i < c.questions.count else { return nil }
        return c.questions[i]
    }

    static func isOpen(_ chapter: String, _ index: Int, pro: Bool) -> Bool {
        if pro { return true }
        return freeChapters.contains(chapter) && index < freePerChapter
    }

    /// Today's question: deterministic by day, skipping questions already answered when possible.
    static func todays(day: Int, answered: Set<String>, pro: Bool) -> String {
        var pool: [String] = []
        for c in chapters {
            for i in c.questions.indices where isOpen(c.id, i, pro: pro) {
                pool.append(key(c.id, i))
            }
        }
        let fresh = pool.filter { !answered.contains($0) }
        let list = fresh.isEmpty ? pool : fresh
        let n = abs(day) % max(list.count, 1)
        return list[n]
    }
}

/// Time Capsule rules: a capsule is sealed until its open date.
enum CapsuleRules {
    static let freeLimit = 1
    static let minimumDays = 1

    static func isSealed(openOn: Date, now: Date) -> Bool { now < openOn }

    static func daysLeft(openOn: Date, now: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> Int {
        let a = calendar.startOfDay(for: now)
        let b = calendar.startOfDay(for: openOn)
        let d = calendar.dateComponents([.day], from: a, to: b).day ?? 0
        return max(d, 0)
    }

    static func canCreate(existing: Int, pro: Bool) -> Bool { pro || existing < freeLimit }
}

/// Formats seconds as m:ss.
enum TapeTime {
    static func text(_ seconds: Double) -> String {
        let s = max(0, Int(seconds.rounded()))
        let m = s / 60
        let r = s % 60
        return r < 10 ? "\(m):0\(r)" : "\(m):\(r)"
    }
}
