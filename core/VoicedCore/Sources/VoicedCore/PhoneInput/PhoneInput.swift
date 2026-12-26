import Foundation
import Network

/// Typing on the Mac with the phone's voice: the iPhone app sends each sentence it commits to a
/// Mac on the same network, and the voiced service (core/) types it wherever the cursor is,
/// such as a terminal prompt. The Mac advertises itself over Bonjour; the phone finds it and
/// connects over TCP. The service keeps a copy of the decoding side; keep the two in step.
///
/// Each message is one JSON object on a line of its own, so later versions can add fields that
/// older ones ignore.
public enum PhoneInput {
    /// The Bonjour service type the Mac advertises and the phone browses for.
    public static let serviceType = "_voiced-input._tcp"

    /// What the Mac does with a sentence, chosen on the phone ("Send to Mac" → mode).
    public enum Mode: String, Codable, CaseIterable, Identifiable, Sendable {
        /// Typed at the cursor, such as a terminal prompt, and left there to check or add to.
        case type
        /// Typed at the cursor and followed by Return, which sends it at a prompt.
        case typeAndReturn
        /// Carried out by Claude Code in a Terminal window on the Mac.
        case claude

        public var id: String { rawValue }
    }

    public struct Message: Codable, Equatable, Sendable {
        public var text: String
        /// Missing from phones older than the modes, and unknown for modes added later: both
        /// are typed at the cursor.
        public var mode: Mode
        /// The Mac folder Claude Code runs in, for `claude`, set on the phone; `~` stands for the
        /// home folder. Missing or empty: the home folder.
        public var folder: String?
        /// The transcript line the sentence is, so the Mac's run for it shows under that line.
        public var line: String?
        /// For `claude`: the record the sentence is in. The Mac continues the conversation only
        /// for the record of the sentence before; another record starts a new one.
        public var record: String?
        /// For `claude`: the earlier requests of the same record and what Claude concluded, oldest
        /// first, which the Mac gives Claude along with this one.
        public var history: [ClaudeExchange]?

        public init(text: String, mode: Mode = .type, folder: String? = nil, line: String? = nil, record: String? = nil,
                    history: [ClaudeExchange]? = nil) {
            self.text = text
            self.mode = mode
            self.folder = folder
            self.line = line
            self.record = record
            self.history = history
        }

        public init(from decoder: any Swift.Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            text = try container.decode(String.self, forKey: .text)
            mode = (try? container.decodeIfPresent(Mode.self, forKey: .mode)) ?? .type
            folder = try? container.decodeIfPresent(String.self, forKey: .folder)
            line = try? container.decodeIfPresent(String.self, forKey: .line)
            record = try? container.decodeIfPresent(String.self, forKey: .record)
            history = try? container.decodeIfPresent([ClaudeExchange].self, forKey: .history)
        }
    }

    /// The bytes sent for one sentence: its message as JSON, ended by a line feed. JSON escapes
    /// any line break inside the text, so a line feed only ever ends a message.
    public static func encode(_ text: String, mode: Mode = .type, folder: String? = nil, line: String? = nil,
                              record: String? = nil, history: [ClaudeExchange]? = nil) -> Data {
        var data = (try? JSONEncoder().encode(Message(text: text, mode: mode, folder: folder, line: line, record: record,
                                                      history: history))) ?? Data()
        data.append(0x0A)
        return data
    }

    /// The bytes sent for a command to one of the Mac's Claude Code runs.
    public static func encode(_ command: ClaudeRunCommand) -> Data {
        var data = (try? JSONEncoder().encode(command)) ?? Data()
        data.append(0x0A)
        return data
    }

    /// Collects bytes from the Mac and hands back the run events completed by them.
    public struct EventDecoder: Sendable {
        private var buffer = Data()

        public init() {}

        public mutating func feed(_ data: Data) -> [ClaudeRunEvent] {
            buffer.append(data)
            var events: [ClaudeRunEvent] = []
            while let end = buffer.firstIndex(of: 0x0A) {
                let line = buffer[buffer.startIndex..<end]
                buffer.removeSubrange(buffer.startIndex...end)
                if let event = try? JSONDecoder().decode(ClaudeRunEvent.self, from: line) { events.append(event) }
            }
            return events
        }
    }

    /// Collects received bytes and hands back the messages completed by them. A message split
    /// across reads waits in the buffer for its end; a line that is not a message is dropped.
    public struct Decoder: Sendable {
        private var buffer = Data()

        public init() {}

        public mutating func feed(_ data: Data) -> [Message] {
            buffer.append(data)
            var messages: [Message] = []
            while let end = buffer.firstIndex(of: 0x0A) {
                let line = buffer[buffer.startIndex..<end]
                buffer.removeSubrange(buffer.startIndex...end)
                if let message = try? JSONDecoder().decode(Message.self, from: line) {
                    messages.append(message)
                }
            }
            return messages
        }
    }

    /// What is typed for a received sentence. Sentences typed one after another must not run
    /// together: one ending in a Latin letter or ASCII punctuation is followed by a space, while
    /// Chinese and Japanese, written without spaces, are typed as they are. Nothing is added
    /// when Return follows, which ends the line anyway.
    public static func typedText(for text: String, pressesReturn: Bool) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !pressesReturn, let last = trimmed.unicodeScalars.last, last.isASCII else { return trimmed }
        return trimmed + " "
    }
}

/// The system a machine running the voiced service has, from the `os` key of its Bonjour TXT
/// record.
public enum MachinePlatform: Sendable {
    case mac
    case windows

    init?(txt value: String?) {
        switch value {
        case "macos": self = .mac
        case "windows": self = .windows
        default: return nil
        }
    }

    /// The system's name, the same in every language.
    public var name: String {
        switch self {
        case .mac: "macOS"
        case .windows: "Windows"
        }
    }
}

/// What a machine's Bonjour TXT record says about it, for the list of machines: its system and
/// addresses on the local network. (Its name, which the service is advertised under, is its host
/// name.) Each is nil when the service does not say, as older ones do not.
public struct MachineInfo: Equatable, Sendable {
    public var platform: MachinePlatform?
    /// IPv4, comma-separated when there are several.
    public var ip: String?

    init(txt: NWTXTRecord) {
        platform = MachinePlatform(txt: txt["os"])
        ip = txt["ip"].flatMap { $0.isEmpty ? nil : $0 }
    }

    /// The parts known, in order: system, address.
    public var parts: [String] {
        [platform?.name, ip].compactMap { $0 }
    }
}

/// The phone's side: finds the machines (Mac or Windows) running the voiced service on the local
/// network, keeps a connection to each one sent to and sends them sentences. Connects to every
/// machine chosen by name, and to none while none is chosen, and looks again whenever a
/// connection ends. A sentence sent while no machine is
/// connected is dropped rather than typed late. Each machine tells it over the same connection
/// how the Claude Code runs of Run sentences go.
@MainActor
public final class PhoneInputSender: ObservableObject {
    /// The names of the machines sentences go to, sorted; empty while none is connected.
    @Published public private(set) var connectedNames: [String] = []
    /// The names of the machines found on the network, sorted.
    @Published public private(set) var availableNames: [String] = []
    /// What each machine found says about itself, by name; kept for machines no longer found, so a
    /// chosen machine that is away still shows what it was.
    @Published public private(set) var machines: [String: MachineInfo] = [:]
    /// Whether the sender is looking for, or connected to, a machine.
    @Published public private(set) var isActive = false
    /// The machines' Claude Code runs, by id, as last heard, each with the machine it is on; a
    /// machine's are replaced whenever a connection to it opens.
    @Published public private(set) var runs: [String: ClaudeRun] = [:]
    /// The machines to connect to, by their Bonjour names; empty connects to none. A chosen
    /// machine that is not on the network is not connected, and no other takes its place.
    public var preferredNames: [String] = [] {
        didSet {
            guard Set(preferredNames) != Set(oldValue) else { return }
            reconcile()
        }
    }

    /// The first machine connected, for where one stands for all: nil while none is.
    public var connectedName: String? { connectedNames.first }

    /// Whether `machine` is connected; with nil, whether any machine is.
    public func isConnected(to machine: String?) -> Bool {
        machine.map(connectedNames.contains) ?? !connectedNames.isEmpty
    }

    private struct Link {
        let connection: NWConnection
        /// Whether the connection has opened, so sentences can go out on it.
        var ready = false
    }

    private let queue = DispatchQueue(label: "Voiced.PhoneInputSender")
    private var browser: NWBrowser?
    /// The connections open or opening, by the machine's name.
    private var links: [String: Link] = [:]
    /// Each machine's runs, by its name and then the run's id.
    private var machineRuns: [String: [String: ClaudeRun]] = [:]
    private var results: [NWBrowser.Result] = []
    private var retry: Task<Void, Never>?

    public init() {}

    public func start() {
        guard browser == nil else { return }
        isActive = true
        // With the TXT record, which says what system the machine has and its address.
        let browser = NWBrowser(for: .bonjourWithTXTRecord(type: PhoneInput.serviceType, domain: nil), using: .tcp)
        browser.browseResultsChangedHandler = { [weak self] results, _ in
            Task { @MainActor in self?.browsed(results, by: browser) }
        }
        browser.stateUpdateHandler = { [weak self] state in
            guard case .failed = state else { return }
            Task { @MainActor in self?.restartBrowser(browser) }
        }
        self.browser = browser
        browser.start(queue: queue)
    }

    /// Looks for machines again from scratch, for a machine that has just started its service or
    /// one that went away without saying so. A machine already connected stays connected; a
    /// connection still trying to open is given up and tried again once machines are found.
    public func refresh() {
        guard isActive else { return }
        retry?.cancel()
        retry = nil
        browser?.cancel()
        browser = nil
        results = []
        availableNames = []
        for (name, link) in links where !link.ready {
            link.connection.cancel()
            links[name] = nil
        }
        start()
    }

    /// The system of the machine called `name`, when it said.
    public func platform(of name: String?) -> MachinePlatform? {
        name.flatMap { machines[$0]?.platform }
    }

    public func stop() {
        isActive = false
        retry?.cancel()
        retry = nil
        browser?.cancel()
        browser = nil
        results = []
        availableNames = []
        for link in links.values { link.connection.cancel() }
        links = [:]
        publishConnected()
    }

    /// Sends one sentence to `name`, or with nil to every machine connected, to handle as `mode`
    /// says; `folder` is where Claude Code runs it in `claude` mode, with `history`, the
    /// conversation so far, for Claude to refer to, and `record`, the record it is in: a sentence
    /// of another record starts a new conversation. Returns the machines it went out to: none
    /// when none is connected.
    @discardableResult
    public func send(_ text: String, mode: PhoneInput.Mode = .type, folder: String? = nil, line: String? = nil,
                     record: String? = nil, history: [ClaudeExchange]? = nil, to name: String? = nil) -> [String] {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        let data = PhoneInput.encode(trimmed, mode: mode, folder: mode == .claude ? folder : nil,
                                     line: mode == .claude ? line : nil,
                                     record: mode == .claude ? record : nil,
                                     history: mode == .claude && history?.isEmpty == false ? history : nil)
        let names = connectedNames.filter { name == nil || $0 == name }
        for name in names {
            guard let connection = links[name]?.connection else { continue }
            connection.send(content: data, completion: sent(on: connection, name: name))
        }
        return names
    }

    /// Stops a run, or allows or denies the tool it waits on, on the machine the run is on.
    /// Returns false when that machine is not connected.
    @discardableResult
    public func send(_ command: ClaudeRunCommand) -> Bool {
        guard let name = runs[command.run]?.machine, let link = links[name], link.ready else { return false }
        link.connection.send(content: PhoneInput.encode(command), completion: sent(on: link.connection, name: name))
        return true
    }

    /// A send that fails means the connection is no longer of use.
    private func sent(on connection: NWConnection, name: String) -> NWConnection.SendCompletion {
        .contentProcessed { [weak self] error in
            guard error != nil else { return }
            Task { @MainActor in self?.lose(connection, name: name) }
        }
    }

    private func browsed(_ results: Set<NWBrowser.Result>, by browser: NWBrowser) {
        guard self.browser === browser else { return }
        self.results = results.sorted { Self.name(of: $0.endpoint) < Self.name(of: $1.endpoint) }
        let names = self.results.map { Self.name(of: $0.endpoint) }
        if names != availableNames { availableNames = names }
        var machines = self.machines
        for result in self.results {
            if case .bonjour(let txt) = result.metadata {
                machines[Self.name(of: result.endpoint)] = MachineInfo(txt: txt)
            }
        }
        if machines != self.machines { self.machines = machines }
        reconcile()
    }

    private func restartBrowser(_ failed: NWBrowser) {
        guard browser === failed else { return }
        browser?.cancel()
        browser = nil
        scheduleRetry { $0.start() }
    }

    /// Brings the connections in line with the machines chosen.
    private func reconcile() {
        guard isActive else { return }
        let wanted = preferredNames
        for name in links.keys where !wanted.contains(name) { drop(name) }
        for name in wanted where links[name] == nil {
            guard let result = results.first(where: { Self.name(of: $0.endpoint) == name }) else { continue }
            connect(to: result, name: name)
        }
        // The runs of a machine no longer sent to are not followed any more.
        let followed = machineRuns.filter { wanted.contains($0.key) }
        if followed.count != machineRuns.count {
            machineRuns = followed
            publishRuns()
        }
    }

    private func connect(to result: NWBrowser.Result, name: String) {
        let connection = NWConnection(to: result.endpoint, using: Self.parameters)
        connection.stateUpdateHandler = { [weak self] state in
            Task { @MainActor in self?.update(connection, name: name, state: state) }
        }
        // A connection whose network is gone (Wi-Fi turned off, out of range) stays ready while TCP
        // retries, so sentences would seem sent: it counts as lost as soon as it cannot be used.
        connection.viabilityUpdateHandler = { [weak self] viable in
            guard !viable else { return }
            Task { @MainActor in self?.lose(connection, name: name) }
        }
        links[name] = Link(connection: connection)
        connection.start(queue: queue)
        receive(on: connection, name: name, decoder: PhoneInput.EventDecoder())
    }

    /// Reads the machine's run events until the connection ends.
    private nonisolated func receive(on connection: NWConnection, name: String, decoder: PhoneInput.EventDecoder) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 64 * 1024) { [weak self] data, _, isComplete, error in
            var decoder = decoder
            let events = data.map { decoder.feed($0) } ?? []
            if !events.isEmpty {
                Task { @MainActor in self?.apply(events, from: connection, name: name) }
            }
            if isComplete || error != nil {
                connection.cancel()
            } else {
                self?.receive(on: connection, name: name, decoder: decoder)
            }
        }
    }

    private func apply(_ events: [ClaudeRunEvent], from connection: NWConnection, name: String) {
        guard links[name]?.connection === connection else { return }
        var runs = machineRuns[name] ?? [:]
        for event in events { event.apply(to: &runs) }
        machineRuns[name] = runs
        publishRuns()
    }

    /// The runs of every machine followed, each marked with its machine. Run ids are random, so
    /// two machines' do not collide.
    private func publishRuns() {
        var merged: [String: ClaudeRun] = [:]
        for (machine, runs) in machineRuns {
            for (id, run) in runs {
                var run = run
                run.machine = machine
                merged[id] = run
            }
        }
        runs = merged
    }

    private func publishConnected() {
        let names = links.filter(\.value.ready).keys.sorted()
        if names != connectedNames { connectedNames = names }
    }

    private func update(_ connection: NWConnection, name: String, state: NWConnection.State) {
        guard links[name]?.connection === connection else { return }
        switch state {
        case .ready:
            links[name]?.ready = true
            publishConnected()
        case .failed, .cancelled, .waiting:
            lose(connection, name: name)
        default:
            break
        }
    }

    /// Gives up `connection`, if it is still the one in use for `name`, and looks for the machine
    /// again. Its runs stay as last heard until it is connected to again.
    private func lose(_ connection: NWConnection, name: String) {
        guard links[name]?.connection === connection else { return }
        connection.cancel()
        links[name] = nil
        publishConnected()
        scheduleRetry { $0.reconcile() }
    }

    /// Ends the connection to a machine no longer sent to.
    private func drop(_ name: String) {
        links[name]?.connection.cancel()
        links[name] = nil
        publishConnected()
    }

    /// TCP with keepalive, so a machine that went away without closing the connection (asleep, off
    /// the network) is noticed within seconds rather than when TCP finally gives up.
    private static var parameters: NWParameters {
        let tcp = NWProtocolTCP.Options()
        tcp.connectionTimeout = 5
        tcp.enableKeepalive = true
        tcp.keepaliveIdle = 5
        tcp.keepaliveInterval = 2
        tcp.keepaliveCount = 3
        return NWParameters(tls: nil, tcp: tcp)
    }

    private func scheduleRetry(_ action: @escaping @MainActor (PhoneInputSender) -> Void) {
        retry?.cancel()
        retry = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled, let self, self.isActive else { return }
            action(self)
        }
    }

    private static func name(of endpoint: NWEndpoint) -> String {
        if case .service(let name, _, _, _) = endpoint { return name }
        return endpoint.debugDescription
    }
}
