import Foundation

/// Sums up a finished Claude Code run in a sentence, for its bubble and for reading aloud.
public protocol ClaudeRunSummarizing: Sendable {
    /// The summary of `run`, which has ended, in `language`, or with none in the language of its
    /// request; nil when the answer held none.
    func summary(of run: ClaudeRun, in language: AppLanguage?) async throws -> String?
}

/// Asks OpenAI. Only the request and what Claude concluded are sent, not the tool calls.
public struct OpenAIRunSummarizer: ClaudeRunSummarizing {
    public init(apiKey: String, model: String = OpenAIChatCompletion.defaultModel, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.model = model
        self.session = session
    }

    /// How much of Claude's last message goes along, from its end, where the outcome usually is.
    public static let conclusionLimit = 6000

    public let apiKey: String
    public var model: String
    public var session: URLSession

    public func summary(of run: ClaudeRun, in language: AppLanguage? = nil) async throws -> String? {
        let answer = try await OpenAIChatCompletion.complete(
            instructions: Self.instructions(language: language), input: Self.input(for: run),
            apiKey: apiKey, model: model, jsonAnswer: true, session: session)
        return Self.summary(from: answer)
    }

    public static func input(for run: ClaudeRun) -> String {
        let conclusion = run.conclusion ?? ""
        let tail = conclusion.count > conclusionLimit ? "…" + conclusion.suffix(conclusionLimit) : conclusion
        let tools = (run.items ?? []).filter { $0.kind == .tool }.count
        return """
        Request:
        \(run.text)

        Run ended: \(run.state.rawValue), after \(tools) tool call\(tools == 1 ? "" : "s").

        Claude's final message:
        \(tail)
        """
    }

    /// With `language`, the summary is written in it; without, in the language of the request.
    public static func instructions(language: AppLanguage? = nil) -> String {
        let rule = language.map { "Write it in \($0.englishName)" }
            ?? "Write it in the language the request is in (for a request that mixes languages, the one most of it is in)"
        return """
        A user asked Claude Code, a coding agent, to do something by speaking, and may not be \
        looking at the screen. You read the request and how the run ended, and tell them how it \
        went in one short sentence of at most 20 words, which may be read aloud: start with the \
        outcome, such as done, fixed, tests failing, blocked or failed, then the one thing that \
        matters most, or what Claude needs from the user when it asks a question or waits for a \
        decision. Judge only from what the run says. \(rule), with no Markdown, links, code or file \
        paths. Answer with a JSON object only, of the form \
        {"summary": "..."}.
        """
    }

    /// The summary in the service's JSON answer; nil when it has none.
    public static func summary(from answer: String) -> String? {
        guard let object = OpenAIHintProvider.jsonObject(in: answer) else { return nil }
        let text = ((object["summary"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }
}
