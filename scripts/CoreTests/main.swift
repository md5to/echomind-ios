import Foundation
func t(_ ok: Bool, _ m: String) { if !ok { print("FAIL:", m); exit(1) } }

t(Interview.chapters.count == 8, "8 chapters")
t(Interview.questionCount == 120, "120 questions, got \(Interview.questionCount)")
let all = Interview.chapters.flatMap { $0.questions }
t(Set(all).count == all.count, "no duplicate questions")
t(Set(Interview.chapters.map { $0.id }).count == 8, "unique chapter ids")
for c in Interview.chapters {
    for i in c.questions.indices {
        let k = Interview.key(c.id, i)
        t(Interview.question(for: k) == c.questions[i], "key round trip \(k)")
    }
}
t(Interview.question(for: "nope:1") == nil && Interview.question(for: "roots:99") == nil && Interview.question(for: "roots") == nil, "bad keys")
// free plan gates
t(Interview.isOpen("roots", 0, pro: false) && !Interview.isOpen("roots", 4, pro: false), "free roots 0-3")
t(!Interview.isOpen("work", 0, pro: false) && Interview.isOpen("work", 14, pro: true), "pro opens all")
var freeCount = 0
for c in Interview.chapters { for i in c.questions.indices where Interview.isOpen(c.id, i, pro: false) { freeCount += 1 } }
t(freeCount == 12, "12 free questions, got \(freeCount)")
// today's question
for day in 0..<400 {
    let k = Interview.todays(day: day, answered: [], pro: false)
    let parts = k.split(separator: ":")
    t(Interview.isOpen(String(parts[0]), Int(parts[1])!, pro: false), "free today is open")
}
t(Interview.todays(day: 5, answered: [], pro: true) == Interview.todays(day: 5, answered: [], pro: true), "deterministic")
let answered: Set<String> = ["roots:0", "roots:1", "roots:2"]
for day in 0..<50 { t(!answered.contains(Interview.todays(day: day, answered: answered, pro: false)), "skips answered") }
var everything = Set<String>()
for c in Interview.chapters { for i in c.questions.indices { everything.insert(Interview.key(c.id, i)) } }
t(!Interview.todays(day: 3, answered: everything, pro: true).isEmpty, "still a question when all answered")
// capsules
let now = Date(timeIntervalSince1970: 1_800_000_000)
let later = now.addingTimeInterval(10 * 86_400)
t(CapsuleRules.isSealed(openOn: later, now: now) && !CapsuleRules.isSealed(openOn: now, now: later), "sealing")
t(CapsuleRules.daysLeft(openOn: later, now: now) == 10, "days left")
t(CapsuleRules.daysLeft(openOn: now, now: later) == 0, "never negative")
t(CapsuleRules.canCreate(existing: 0, pro: false) && !CapsuleRules.canCreate(existing: 1, pro: false) && CapsuleRules.canCreate(existing: 50, pro: true), "capsule limits")
// time
t(TapeTime.text(0) == "0:00" && TapeTime.text(65) == "1:05" && TapeTime.text(600) == "10:00" && TapeTime.text(-3) == "0:00", "tape time")
print("EchoMind core tests passed")
