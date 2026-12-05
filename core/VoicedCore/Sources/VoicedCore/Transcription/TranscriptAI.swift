import Combine
import Foundation

/// One request policy and lifecycle for both native apps. Merely creating/configuring this
/// service never sends a transcript: hints require opt-in, summaries require an explicit call.
/// A Claude Code run seen going and then ending is summarized whenever an API key is set: only
/// its request and Claude's conclusion are sent, never the transcript.
@MainActor
public final class TranscriptAI: ObservableObject {
    public struct Configuration: Equatable {
        public var apiKey: String
        public var hintsEnabled: Bool
        public var hintModel: String
        public var webSearch: Bool
        /// The language hints and run summaries are written in; nil lets the AI answer in the
        /// language that was spoken.
        public var language: AppLanguage?
        public init(apiKey: String = "", hintsEnabled: Bool = false, hintModel: String = OpenAIChatCompletion.defaultModel,
                    webSearch: Bool = false, language: AppLanguage? = nil) {
            self.apiKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
            self.hintsEnabled = hintsEnabled
            self.hintModel = OpenAIChatCompletion.modelName(hintModel)
            self.webSearch = webSearch
            self.language = language
        }
    }

    @Published public private(set) var hints: [TranscriptHint] = []
    @Published public private(set) var hintError: String?
    @Published public private(set) var summarizingRecordIDs: Set<String> = []
    @Published public private(set) var summaryErrors: [String: String] = [:]
    /// The AI's summary of each finished Claude Code run, by run id.
    @Published public private(set) var runSummaries: [String: String] = [:]
    /// Called with a run and its summary as soon as the summary is in.
    public var onRunSummary: ((ClaudeRun, String) -> Void)?
    /// Called with each new batch of hints as it is shown.
    public var onNewHints: (([TranscriptHint]) -> Void)?
    private var configuration = Configuration()
    private var lines: [TranscriptLine] = []
    private var judged: Set<String> = []
    private var explained: [String] = []
    private var hintTask: Task<Void, Never>?
    private var hintGeneration = UUID()
    private var summaryTokens: [String: UUID] = [:]
    private var summaryTasks: [String: Task<String?, Never>] = [:]
    private let makeHintProvider: (String, String, Bool) -> any TranscriptHinting
    private let makeSummarizer: (String, String) -> any TranscriptSummarizing
    private let makeRunSummarizer: (String, String) -> any ClaudeRunSummarizing
    /// The runs last seen queued or running: only these are summarized when they end, so runs
    /// that had already ended when the device connected are not.
    private var goingRuns: Set<String> = []
    private var runSummaryTasks: [String: Task<Void, Never>] = [:]

    public init(
        makeHintProvider: @escaping (String, String, Bool) -> any TranscriptHinting = { OpenAIHintProvider(apiKey: $0, model: $1, webSearch: $2) },
        makeSummarizer: @escaping (String, String) -> any TranscriptSummarizing = { OpenAISummarizer(apiKey: $0, model: $1) },
        makeRunSummarizer: @escaping (String, String) -> any ClaudeRunSummarizing = { OpenAIRunSummarizer(apiKey: $0, model: $1) }
    ) {
        self.makeHintProvider = makeHintProvider
        self.makeSummarizer = makeSummarizer
        self.makeRunSummarizer = makeRunSummarizer
    }

    public func configure(_ wanted: Configuration, existingLines: [TranscriptLine]) {
        guard wanted != configuration else { return }
        let enabling = !configuration.hintsEnabled && wanted.hintsEnabled
        cancelHints()
        configuration = wanted
        lines = existingLines
        if enabling { judged.formUnion(existingLines.map(\.id)) }
        if !wanted.hintsEnabled || wanted.apiKey.isEmpty { hints = [] }
        hintError = nil
    }

    /// Resumed/old text is never automatically uploaded for hints.
    public func reset(existingLines: [TranscriptLine] = []) {
        cancelHints()
        lines = existingLines
        judged = Set(existingLines.map(\.id))
        explained = []
        hints = []
        hintError = nil
    }

    public func update(_ lines: [TranscriptLine]) {
        self.lines = lines
        requestNextHints()
    }

    public func dismiss(_ hint: TranscriptHint) { hints.removeAll { $0.id == hint.id } }

    /// Takes the machine's runs as they change, and summarizes each run seen going that has
    /// now finished or failed. A stopped run is not: whoever stopped it knows how it went.
    public func watch(_ runs: [String: ClaudeRun]) {
        let ended = runs.values.filter { goingRuns.contains($0.id) && ($0.state == .done || $0.state == .failed) }
        goingRuns = Set(runs.values.filter(\.state.isGoing).map(\.id))
        for run in ended { summarize(run) }
    }

    private func summarize(_ run: ClaudeRun) {
        let config = configuration
        let id = run.id
        guard !config.apiKey.isEmpty, runSummaryTasks[id] == nil, runSummaries[id] == nil else { return }
        let provider = makeRunSummarizer(config.apiKey, config.hintModel)
        runSummaryTasks[id] = Task { [weak self] in
            // On failure the bubble keeps showing what Claude wrote last.
            let text = try? await provider.summary(of: run, in: config.language)
            guard let self, !Task.isCancelled else { return }
            self.runSummaryTasks[id] = nil
            guard let text else { return }
            self.runSummaries[id] = text
            self.onRunSummary?(run, text)
        }
    }

    private func cancelHints() {
        hintGeneration = UUID()
        hintTask?.cancel()
        hintTask = nil
    }

    private func requestNextHints() {
        guard configuration.hintsEnabled, !configuration.apiKey.isEmpty, hintTask == nil else { return }
        let pending = lines.filter { !judged.contains($0.id) }
        guard !pending.isEmpty else { return }
        judged.formUnion(pending.map(\.id))
        let batch = Array(pending.filter { HintTrigger.shouldAsk($0.text) }.suffix(8))
        guard let first = batch.first else { return }
        let context = Array(lines.prefix(while: { $0.id != first.id }).suffix(OpenAIHintProvider.contextLineCount))
        let topics = explained
        let config = configuration
        let generation = hintGeneration
        let provider = makeHintProvider(config.apiKey, config.hintModel, config.webSearch)
        hintTask = Task { [weak self] in
            do {
                let found = try await provider.hints(for: batch, context: context, explained: topics, in: config.language)
                guard let self, !Task.isCancelled, self.hintGeneration == generation else { return }
                let shown = Set(self.lines.map(\.id))
                let kept = found.filter { shown.contains($0.lineID) }
                if !kept.isEmpty {
                    self.hints = kept
                    self.onNewHints?(kept)
                }
                self.explained = Array((self.explained + kept.map(\.topic)).suffix(30))
                self.hintError = nil
            } catch {
                guard let self, !Task.isCancelled, self.hintGeneration == generation else { return }
                self.hintError = error.localizedDescription
            }
            guard let self, self.hintGeneration == generation else { return }
            self.hintTask = nil
            self.requestNextHints()
        }
    }

    /// Call only following a user's summary action. Deleted records cancel their tasks and
    /// cannot be recreated by an answer arriving after deletion.
    public func summarize(_ record: TranscriptRecord, apiKey: String, model: String, language: AppLanguage,
                          enabled: Bool, store: TranscriptHistoryStore) async -> String? {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard enabled, !key.isEmpty, !record.lines.isEmpty, !summarizingRecordIDs.contains(record.id) else { return nil }
        let id = record.id
        let token = UUID()
        summaryTokens[id] = token
        summarizingRecordIDs.insert(id)
        summaryErrors[id] = nil
        let provider = makeSummarizer(key, OpenAIChatCompletion.modelName(model))
        let task = Task<String?, Never> { [weak self] in
            defer {
                if let self, self.summaryTokens[id] == token {
                    self.summaryTokens[id] = nil
                    self.summaryTasks[id] = nil
                    self.summarizingRecordIDs.remove(id)
                }
            }
            do {
                let text = try await provider.summarize(record.lines, in: language)
                guard let self, !Task.isCancelled, self.summaryTokens[id] == token else { return nil }
                try store.saveSummary(text, id: id)
                return text
            } catch {
                guard let self, !Task.isCancelled, self.summaryTokens[id] == token else { return nil }
                self.summaryErrors[id] = error.localizedDescription
                return nil
            }
        }
        summaryTasks[id] = task
        return await task.value
    }

    public func forget(recordID: String) {
        summaryTokens[recordID] = nil
        summaryTasks.removeValue(forKey: recordID)?.cancel()
        summarizingRecordIDs.remove(recordID)
        summaryErrors[recordID] = nil
    }
}
