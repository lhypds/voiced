import AVFoundation
import SwiftUI
import VoicedCore

/// The API key's box. SwiftUI's fields cannot do what it needs: the key wraps at any character,
/// never at a word end or a hyphen; Return ends editing instead of adding a line; and while
/// hidden it shows one dot per character over as many lines as the key takes, where a secure
/// field keeps one line and cuts it short. Hidden edits are applied to the real key by range,
/// as each dot stands for one character.
private struct APIKeyField: UIViewRepresentable {
    @Binding var text: String
    let isRevealed: Bool
    let font: UIFont

    /// Room between the box's edge and the text; the whole box, inset included, takes taps.
    static let inset = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.delegate = context.coordinator
        view.backgroundColor = .clear
        view.textContainerInset = Self.inset
        view.textContainer.lineFragmentPadding = 0
        view.autocapitalizationType = .none
        view.autocorrectionType = .no
        view.spellCheckingType = .no
        view.smartDashesType = .no
        view.smartQuotesType = .no
        view.smartInsertDeleteType = .no
        view.keyboardType = .asciiCapable
        view.returnKeyType = .done
        view.accessibilityIdentifier = "openai-api-key"
        view.accessibilityLabel = "OpenAI API 密钥"
        // The frame SwiftUI gives decides the size, never the text.
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }

    func updateUIView(_ view: UITextView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.render(in: view)
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: APIKeyField

        init(_ parent: APIKeyField) { self.parent = parent }

        private var displayed: String {
            parent.isRevealed ? parent.text : String(repeating: "•", count: (parent.text as NSString).length)
        }

        private var attributes: [NSAttributedString.Key: Any] {
            let style = NSMutableParagraphStyle()
            style.lineBreakMode = .byCharWrapping
            return [.font: parent.font, .foregroundColor: UIColor(MobileTheme.ink), .paragraphStyle: style]
        }

        /// Shows the key, or its dots, keeping the caret where it was.
        func render(in view: UITextView, caret: Int? = nil) {
            let text = displayed
            let attributes = attributes
            view.typingAttributes = attributes
            guard view.text != text || caret != nil || view.font != parent.font else { return }
            let selection = caret.map { NSRange(location: $0, length: 0) } ?? view.selectedRange
            view.attributedText = NSAttributedString(string: text, attributes: attributes)
            let length = (text as NSString).length
            view.selectedRange = NSRange(location: min(selection.location, length), length: 0)
        }

        func textView(_ view: UITextView, shouldChangeTextIn range: NSRange, replacementText replacement: String) -> Bool {
            if replacement == "\n" {
                view.resignFirstResponder()
                return false
            }
            let key = parent.text as NSString
            guard NSMaxRange(range) <= key.length else { return false }
            // A pasted key may carry a line break; it is never part of the key.
            let inserted = replacement.filter { !$0.isNewline }
            parent.text = key.replacingCharacters(in: range, with: inserted)
            render(in: view, caret: range.location + (inserted as NSString).length)
            return false
        }
    }
}

struct MobileSettingsView: View {
    @EnvironmentObject private var model: MobileTranscriber
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false
    /// Whether the API key shows as text. Starts hidden and is never saved.
    @State private var isAPIKeyRevealed = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let apiKeyLines = 4
    /// The key's font: monospaced at the caption size the reader has chosen, small enough that
    /// a whole key fits in the box's four lines on a phone.
    private static var apiKeyFont: UIFont {
        UIFont.monospacedSystemFont(ofSize: UIFont.preferredFont(forTextStyle: .caption1).pointSize, weight: .regular)
    }
    /// Four lines of the key's font plus the box's inset, read again when the text size changes.
    private var apiKeyBoxHeight: CGFloat {
        _ = dynamicTypeSize
        return ceil(Self.apiKeyFont.lineHeight * CGFloat(Self.apiKeyLines)) + APIKeyField.inset.top + APIKeyField.inset.bottom
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink { general } label: { settingsLabel("通用", symbol: "gearshape.fill", color: .gray) }
                    NavigationLink { audio } label: { settingsLabel("音频输入", symbol: "mic.fill", color: .red) }
                    NavigationLink { speech } label: { settingsLabel("朗读", symbol: "speaker.wave.2.fill", color: .orange) }
                    NavigationLink { recognition } label: { settingsLabel("识别", symbol: "waveform", color: .blue) }
                    NavigationLink { translation } label: { settingsLabel("翻译", symbol: "character.bubble.fill", color: .green) }
                    NavigationLink { ai } label: { settingsLabel("AI", symbol: "sparkles", color: VoicedPalette.aiAccent) }
                } header: { pageTitle }
                .listRowBackground(Color.white)
                Section {
                    NavigationLink { about } label: { settingsLabel("关于 Voiced", symbol: "info", color: .gray) }
                }.listRowBackground(Color.white)
            }
            // The cards sit as far below the title as they are apart from each other.
            .listSectionSpacing(24)
            .contentMargins(.top, 0, for: .scrollContent)
            .settingsSurface(title: "设置")
            // The page draws its own title (see `pageTitle`); the bar shows none, but the pages
            // pushed from here still offer "设置" on their back buttons.
            .toolbar { ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1) } }
            .toolbar { Button("完成") { dismiss() }.fontWeight(.semibold).foregroundStyle(MobileTheme.accent) }
        }
        .tint(MobileTheme.accent).preferredColorScheme(.light)
        .environment(\.locale, Locale(identifier: model.appLanguage.code))
        .modifier(MobileErrorAlert(model: model))
    }

    /// "设置" in the wordmark's face and colour, as large as the wordmark on the main screen. Drawn
    /// in the list rather than as the bar's large title: the page's dark text would turn that dark.
    private var pageTitle: some View {
        Text("设置")
            .font(.custom("GillSans-Bold", size: 34, relativeTo: .largeTitle))
            .foregroundStyle(MobileTheme.accent)
            .textCase(nil)
            .accessibilityAddTraits(.isHeader)
            // Flush with the cards' left edge, as the bar's large title was, and 24 pt above them:
            // the section header keeps about 14 pt under its content by itself.
            .padding(.leading, -16)
            .padding(.bottom, 10)
    }

    private func settingsLabel(_ title: String, symbol: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                .frame(width: 30, height: 30)
                // A rounded square, as the system Settings app and the macOS settings sidebar use.
                .background(color, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            Text(LocalizedStringKey(title))
        }.padding(.vertical, 2)
    }

    private var general: some View {
        Form {
            Section {
                NavigationLink {
                    List {
                        Section {
                            ForEach(AppLanguage.allCases) { language in
                                Button {
                                    model.appLanguage = language
                                } label: {
                                    HStack {
                                        Text(language.nativeName).foregroundStyle(MobileTheme.ink)
                                        Spacer()
                                        if model.appLanguage == language {
                                            Image(systemName: "checkmark")
                                                .fontWeight(.semibold).foregroundStyle(MobileTheme.accent)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, minHeight: 32)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(model.appLanguage == language ? .isSelected : [])
                            }
                        }.listRowBackground(Color.white)
                    }.settingsSurface(title: "界面语言")
                } label: {
                    HStack {
                        Text("界面语言")
                        Spacer()
                        Text(model.appLanguage.nativeName).foregroundStyle(.secondary)
                    }
                }.accessibilityIdentifier("interface-language")
                ChoicePicker("点击条目", selection: $model.lineClickAction, options: LineClickAction.allCases) { action in
                    Text(verbatim: model.strings.lineClickActionName(action))
                }
            } footer: { Text("识别过程中点击始终复制。播放时再次点击任意条目停止。") }.listRowBackground(Color.white)
            Section {
                ChoicePicker("时间戳", selection: $model.timestampID,
                             options: [TimestampMode.relative.rawValue, TimestampMode.current.rawValue]) { id in
                    Text(LocalizedStringKey(id == TimestampMode.relative.rawValue ? "相对时间" : "当前时间"))
                }
                Toggle("显示日期", isOn: $model.showDate).disabled(model.timestampID == TimestampMode.relative.rawValue)
            } header: { Text("转写显示") } footer: { Text("相对时间从本次录音开始计时。当前时间显示每句话说出时的时间。") }
                .listRowBackground(Color.white)
            Section {
                Toggle("允许横屏", isOn: $model.allowLandscape)
            } footer: { Text("关闭后界面始终保持竖屏，不随设备旋转。") }
                .listRowBackground(Color.white)
            Section {
                // Which machine and what it does are set with the main screen's machine button
                // (SendToMachineSheet).
                Toggle("发送到电脑", isOn: $model.sendToMacEnabled)
            } footer: { Text("打开后，按住麦克风说话，松开前说的话会发送到同一网络中运行 voiced 服务的电脑（Mac 或 Windows）；正在录音时也可以按住。发到哪台电脑、怎么处理（“输入”到电脑的光标处，或交给电脑上的 Claude Code “执行”），在主界面左下角的电脑按钮里设置。发送的话在记录中以蓝色显示。单击麦克风只开始或停止录音，不发送。需在电脑上运行 voiced service start 启动 voiced 服务。未连接时说的话不会补发。") }
                .listRowBackground(Color.white)

            Section {
                Button("重置所有设置", role: .destructive) { confirmReset = true }.disabled(model.locked)
            } footer: { Text("重置偏好和 API 密钥，不删除历史记录、录音或已下载模型。") }.listRowBackground(Color.white)
        }
        .settingsSurface(title: "通用")
        .confirmationDialog("重置所有设置？", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("重置", role: .destructive) { model.resetSettings() }
            Button("取消", role: .cancel) {}
        }
    }

    private var recognition: some View {
        Form {
            Section {
                ChoicePicker("识别模型", selection: $model.engineID, options: RecognitionEngine.available.map(\.rawValue)) { id in
                    Text(RecognitionEngine(rawValue: id)?.displayName ?? id)
                }.disabled(model.locked)
                let languages = RecognitionLanguage.choices(for: model.engine)
                ChoicePicker("识别语言", selection: $model.languageID, options: languages.map(\.id)) { id in
                    let language = languages.first { $0.id == id }
                    return Text(language.map { $0.isAutomatic ? model.strings.automaticDetection : $0.nativeName } ?? id)
                }.disabled(model.locked)
                if model.languageID == "auto" {
                    NavigationLink("自动检测语言范围") { detectionLanguages }.disabled(model.locked)
                }
                NavigationLink { promptEditor } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("识别提示词")
                        if model.engine == .apple {
                            Text("Apple Speech 不支持").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            } header: { Text("本地语音识别") } footer: {
                Text("建议优先使用 Apple Speech，无需加载，但识别时仅支持单一语言，不适合用于多语言交流和翻译。Whisper 模型首次选择时需联网下载，首次加载可能需要几分钟；完成后可离线识别。")
            }.listRowBackground(Color.white)
            Section {
                Button {
                    if model.previewActive || model.busy { model.stop() } else { model.startPreview() }
                } label: {
                    HStack {
                        Text(model.previewActive ? model.strings.stopPreview : model.busy ? model.strings.cancel : model.strings.startPreview)
                        Spacer()
                        if model.busy { ProgressView() }
                    }
                }.disabled(model.recording || model.stopping || model.calibrating || model.downloadingVoiceFilter)
                if model.previewActive {
                    ProgressView(value: min(Double(model.level) * 8, 1))
                    Text(model.previewText.isEmpty ? model.strings.subtitle : model.previewText).textSelection(.enabled)
                }
                if model.busy { Text(LocalizedStringKey(model.status)).font(.caption).foregroundStyle(.secondary) }
            } header: { Text("识别预览") } footer: { Text("使用当前设置试听，不写入正文、历史或录音文件，也不发送 AI 请求。") }
                .listRowBackground(Color.white)
        }.settingsSurface(title: "识别")
            .onDisappear { if model.previewActive || model.busy { model.stop() } }
    }

    private var detectionLanguages: some View {
        List {
            Section {
                Button {
                    model.detectionLanguages = []
                } label: { HStack { Text("所有语言"); Spacer(); if model.detectionLanguages.isEmpty { Image(systemName: "checkmark") } } }
                ForEach(RecognitionLanguage.detectable) { language in
                    Button {
                        if model.detectionLanguages.contains(language.id) { model.detectionLanguages.removeAll { $0 == language.id } }
                        else { model.detectionLanguages.append(language.id) }
                    } label: {
                        HStack { Text(language.nativeName).foregroundStyle(MobileTheme.ink); Spacer(); if model.detectionLanguages.contains(language.id) { Image(systemName: "checkmark") } }
                    }
                }
            } footer: { Text("留空表示不限制。只选一种时请直接在识别语言中固定该语言。") }.listRowBackground(Color.white)
        }.settingsSurface(title: "自动检测语言范围")
    }

    private var promptEditor: some View {
        Form {
            Section {
                // A fixed height keeps the row from resizing with the text; the editor scrolls instead.
                TextEditor(text: $model.promptText).font(.footnote.monospaced()).frame(height: 320)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
            } footer: {
                Text(model.engine == .apple
                     ? "Apple Speech 不支持识别提示词，切换到 Whisper 模型后生效。每行一个人名、产品名或术语；# 开头的行被忽略。"
                     : "每行一个人名、产品名或术语；# 开头的行被忽略。下一次识别或预览生效，最多使用前 223 个 token。")
            }
                .listRowBackground(Color.white)
        }.settingsSurface(title: "识别提示词").onDisappear { model.savePrompt() }
    }

    private var audio: some View {
        Form {
            Section {
                ChoicePicker("输入设备", selection: $model.selectedInputID,
                             options: [nil] + model.availableInputs.map { Optional($0.uid) }) { uid in
                    guard let input = model.availableInputs.first(where: { $0.uid == uid }) else { return Text("系统默认麦克风") }
                    return Text(input.portName)
                }.disabled(model.locked)
                Button("刷新输入设备") { model.refreshInputs() }.disabled(model.locked)
                VStack(alignment: .leading, spacing: 8) {
                    Text(model.strings.inputLevel).font(.caption).foregroundStyle(.secondary)
                    LevelMeter(level: model.inputLevelMonitor.level, threshold: model.speechEnergyFloor).frame(height: 6)
                }
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(model.strings.inputGain)
                        Spacer()
                        Text(String(format: "%+.0f dB", model.inputGain)).monospacedDigit().foregroundStyle(.secondary)
                    }
                    Slider(value: $model.inputGain, in: InputGain.range, step: 1).accessibilityLabel(model.strings.inputGain)
                    Text(model.strings.inputGainHint).font(.caption).foregroundStyle(.secondary)
                }.padding(.vertical, 4)
                if model.inputGain != 0 { Button(model.strings.resetToDefault) { model.inputGain = 0 } }
                LabeledContent { Text("前台录音") } label: { Text("录音方式") }
            } footer: { Text("使用系统提供的麦克风或外接输入。来电或进入后台时会结束录音，已采集音频会保存。") }.listRowBackground(Color.white)
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("能量阈值")
                        Spacer()
                        Text(model.speechEnergyFloor, format: .number.precision(.fractionLength(3))).monospacedDigit().foregroundStyle(.secondary)
                    }
                    Slider(value: $model.speechEnergyFloor, in: LiveTranscriber.speechEnergyFloorRange).accessibilityLabel("能量阈值")
                }.padding(.vertical, 4)
                Button("恢复默认阈值") { model.speechEnergyFloor = LiveTranscriber.defaultSpeechEnergyFloor }
            } footer: { Text("低于此音量的声音不会触发识别。声音较轻或距离较远时可适当调低。") }
                .listRowBackground(Color.white)
            Section {
                Toggle("降噪", isOn: $model.noiseReduction).disabled(model.locked || model.noiseProfile == nil)
                if model.noiseProfile != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(model.strings.denoisedLevel).font(.caption).foregroundStyle(.secondary)
                        LevelMeter(level: model.inputLevelMonitor.denoisedLevel, threshold: model.speechEnergyFloor).frame(height: 6)
                    }
                }
                HStack { Text("噪声样本"); Spacer(); Text(LocalizedStringKey(model.noiseProfile == nil ? "未采集" : "已采集")).foregroundStyle(.secondary) }
                Button {
                    if model.calibrating { model.stop() } else { model.calibrateNoise() }
                } label: {
                    HStack { Text(model.calibrating ? model.strings.cancel : model.strings.calibrateNoise); Spacer(); if model.calibrating { ProgressView() } }
                }.disabled(model.locked && !model.calibrating)
            } footer: { Text("测量时请保持安静约 2 秒。采集背景噪声并自动调整阈值；开启降噪后会先处理输入再识别。") }
                .listRowBackground(Color.white)
            Section {
                Toggle("人声过滤", isOn: $model.voiceFilter).disabled(model.locked)
                    .onChange(of: model.voiceFilter) { _, enabled in if enabled { model.prepareVoiceFilter() } }
                if model.downloadingVoiceFilter { HStack { ProgressView(); Text("下载人声检测模型…") } }
            } footer: { Text("使用与 Mac 相同的 Silero VAD 模型过滤音乐等非人声。首次开启需下载约 1 MB 模型。") }
                .listRowBackground(Color.white)
            Section {
                Button { if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } } label: {
                    HStack { Text("麦克风权限"); Spacer(); Image(systemName: "arrow.up.right") }
                }
            } footer: { Text("在系统设置中管理 Voiced 的麦克风访问权限。") }.listRowBackground(Color.white)
        }.settingsSurface(title: "音频输入").onAppear { model.showAudioInputs() }
            .onDisappear { model.stopInputMeter() }
            .onChange(of: model.selectedInputID) { _, _ in model.startInputMeter() }
    }

    /// What is read aloud, ticked one by one, and the voice for each language read in.
    private var speech: some View {
        Form {
            Section {
                speechCheck(model.strings.translation, isOn: $model.speakTranslation)
                speechCheck(model.strings.claudeSummary, isOn: $model.readRunSummary)
                speechCheck(model.strings.aiSuggestion, isOn: $model.speakHints)
            } header: { Text(verbatim: model.strings.readAloud) } footer: { Text(verbatim: model.strings.readAloudHint) }.listRowBackground(Color.white)
            // The translations' voices, one per language translated into.
            if model.speakTranslation && !model.translationTargets.isEmpty {
                Section {
                    ForEach(model.translationTargets) { language in
                        voicePicker(language.nativeName, language: language.code,
                                    selection: Binding(get: { model.speechVoices[language.code] }, set: { model.speechVoices[language.code] = $0 }))
                        Button { model.previewVoice(language) } label: {
                            Label { Text(language.nativeName) } icon: { Image(systemName: "speaker.wave.2").imageScale(.small) }
                        }
                    }
                } header: { Text(verbatim: model.strings.translationVoices) }
                    .listRowBackground(Color.white)
            }
            // Claude summaries and AI hints each have voices of their own, apart from the
            // translations'; the AI answers in the language spoken, so one per language the user
            // adds, and a language not added is read in its default voice.
            ForEach(SpeechKind.allCases.filter(model.speaks), id: \.self) { speech in
                let languages = model.voiceLanguages(for: speech)
                Section {
                    ForEach(languages, id: \.self) { language in
                        let name = model.languageName(language)
                        voicePicker(name, language: language,
                                    selection: Binding(get: { model.voiceID(for: speech, language: language) },
                                                       set: { model.setVoiceID($0, for: speech, language: language) }))
                        Button { model.previewVoice(for: speech, language: language) } label: {
                            Label { Text(verbatim: name) } icon: { Image(systemName: "speaker.wave.2").imageScale(.small) }
                        }
                        // The interface language always keeps its row.
                        if language != model.appLanguage.code {
                            Button(role: .destructive) { model.removeVoiceLanguage(language, for: speech) } label: {
                                Label { Text(model.strings.delete) } icon: { Image(systemName: "trash").imageScale(.small) }
                            }
                            // The settings' tint would otherwise win over the destructive role's red.
                            .foregroundStyle(.red)
                        }
                    }
                    let remaining = model.addableVoiceLanguages(for: speech)
                    if !remaining.isEmpty {
                        Menu {
                            ForEach(remaining, id: \.self) { language in
                                Button(model.languageName(language)) { model.addVoiceLanguage(language, for: speech) }
                            }
                        } label: {
                            Label(model.strings.addVoiceLanguage, systemImage: "plus")
                        }
                    }
                } header: { Text(verbatim: model.strings.voiceHeading(speech)) } footer: {
                    Text(verbatim: speech == .row ? model.strings.rowVoiceHint
                         : model.lockedAILanguage.map { model.strings.aiVoiceLockedHint($0.nativeName) } ?? model.strings.aiVoiceHint)
                }
                    .listRowBackground(Color.white)
            }
        }.settingsSurface(title: "朗读")
    }

    private func voicePicker(_ title: String, language: String, selection: Binding<String?>) -> some View {
        let voices = TranslationSpeaker.voices(for: language)
        return ChoicePicker(title, selection: selection, options: [nil] + voices.map { Optional($0.id) }) { id in
            guard let voice = voices.first(where: { $0.id == id }) else { return Text("系统默认") }
            return Text("\(voice.name) · \(voice.language)")
        }
    }

    /// A row that ticks on and off, the way iOS lists a choice among several that may all be on.
    private func speechCheck(_ title: String, isOn: Binding<Bool>) -> some View {
        Button { isOn.wrappedValue.toggle() } label: {
            HStack {
                Text(verbatim: title).foregroundStyle(MobileTheme.ink)
                Spacer()
                if isOn.wrappedValue { Image(systemName: "checkmark").fontWeight(.semibold) }
            }
            .contentShape(Rectangle())
        }
        .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }

    private var translation: some View {
        Form {
            Section {
                Toggle("翻译", isOn: $model.translationEnabled).disabled(!model.translationAvailable)
                ChoicePicker("主要文字", selection: $model.translationEmphasis, options: [TranslationEmphasis.original, .translation]) { emphasis in
                    Text(LocalizedStringKey(emphasis == .original ? "原文" : "译文"))
                }.accessibilityIdentifier("translation-emphasis")
            } footer: {
                Text(model.translationAvailable ? LocalizedStringKey("由系统在本机翻译，不会上传。首次使用需下载语言包。") : LocalizedStringKey("翻译需要 iOS 18 或更高版本。"))
            }.listRowBackground(Color.white)
            if model.translationAvailable {
                // All rules share one section and one header, like the other pages' groups.
                Section {
                    ForEach($model.translationRules) { $rule in
                        ChoicePicker("来源语言", selection: $rule.source, options: [nil] + AppLanguage.allCases.map(Optional.init)) { language in
                            language.map { Text($0.nativeName) } ?? Text("任意语言")
                        }.accessibilityIdentifier("translation-source")
                        ChoicePicker("目标语言", selection: $rule.target, options: AppLanguage.allCases) { Text($0.nativeName) }
                            .accessibilityIdentifier("translation-target")
                        Button(role: .destructive) {
                            let id = rule.id
                            model.translationRules.removeAll { $0.id == id }
                        } label: {
                            Label { Text(model.strings.delete) } icon: { Image(systemName: "trash").imageScale(.small) }
                        }
                        // The settings' tint would otherwise win over the destructive role's red.
                        .foregroundStyle(.red)
                    }
                    Button("添加翻译规则", systemImage: "plus") {
                        let used = Set(model.translationRules.compactMap(\.source))
                        if let source = AppLanguage.allCases.first(where: { !used.contains($0) }) {
                            model.translationRules.append(TranslationRule(source: source, target: model.appLanguage))
                        }
                    }
                } header: { Text("翻译规则") } footer: { Text("优先匹配指定语言，再匹配任意语言规则。相同来源的首条规则生效。") }
                    .listRowBackground(Color.white)
                if let error = model.translationError {
                    Section { Text(error).foregroundStyle(.red); Button("重试翻译") { model.configureTranslation() } }.listRowBackground(Color.white)
                }
            }
        }.settingsSurface(title: "翻译")
    }

    private var ai: some View {
        Form {
            Section {
                // As on macOS: what the field is for on the first line, with where to get a key, and
                // the field on the second, so the title stays once a key has been entered.
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        // The smaller link sits on the title's baseline, not centred beside it.
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("OpenAI API 密钥")
                            Link("获取密钥", destination: URL(string: "https://platform.openai.com/api-keys")!)
                                .font(.footnote).foregroundStyle(MobileTheme.accent)
                                // Only the link opens the page, not a tap anywhere on the row.
                                .buttonStyle(.borderless)
                        }
                        Spacer()
                        // Shows or hides the key, as the eye on macOS does.
                        Button { isAPIKeyRevealed.toggle() } label: {
                            Image(systemName: isAPIKeyRevealed ? "eye.slash" : "eye")
                                .foregroundStyle(MobileTheme.accent)
                                // Both symbols take the same room, so the row does not shift.
                                .frame(width: 28, height: 28)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        // Through the string catalog: a plain String label would stay Chinese.
                        .accessibilityLabel(Text(LocalizedStringKey(isAPIKeyRevealed ? "隐藏密钥" : "显示密钥")))
                        .accessibilityIdentifier("reveal-api-key")
                    }
                    // A box four lines tall in both states. The key, or one dot per character while
                    // hidden, wraps at any character inside it. Its height never follows the text.
                    APIKeyField(text: $model.apiKey, isRevealed: isAPIKeyRevealed, font: Self.apiKeyFont)
                        .frame(maxWidth: .infinity, minHeight: apiKeyBoxHeight, maxHeight: apiKeyBoxHeight)
                        .overlay(alignment: .topLeading) {
                            if model.apiKey.isEmpty {
                                Text(verbatim: "sk-…").font(Font(Self.apiKeyFont)).foregroundStyle(.tertiary)
                                    .padding(EdgeInsets(top: APIKeyField.inset.top, leading: APIKeyField.inset.left,
                                                        bottom: 0, trailing: 0))
                                    .allowsHitTesting(false).accessibilityHidden(true)
                            }
                        }
                        .background(MobileTheme.card, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .padding(.vertical, 6)
            } footer: { Text("密钥保存在此设备的设置中。开启 AI 提示后，仅值得询问的新句子及前文会发送给 OpenAI；摘要只在点击生成时发送整段文字。API 使用由你的 OpenAI 账户计费。") }
                .listRowBackground(Color.white)
            Section {
                Toggle("AI 提示", isOn: $model.aiHintsEnabled)
                modelPicker("提示模型", selection: $model.hintModel)
                Toggle("联网搜索", isOn: $model.hintWebSearch)
                Toggle(model.strings.lockAIHintLanguage, isOn: $model.hintLanguageLocked)
                if model.hintLanguageLocked {
                    ChoicePicker(model.strings.aiHintLanguage, selection: $model.hintLanguage, options: AppLanguage.allCases) { Text($0.nativeName) }
                }
            } footer: {
                VStack(alignment: .leading, spacing: 6) {
                    Text("联网搜索需要所选模型支持搜索工具，可能增加等待时间与费用。提示会自动消失，轻点可固定，再次轻点取消固定。")
                    Text(verbatim: model.strings.lockAIHintLanguageHint)
                }
            }
                .listRowBackground(Color.white)
            Section {
                Toggle("AI 摘要", isOn: $model.summaryEnabled)
                modelPicker("摘要模型", selection: $model.summaryModel)
            } footer: { Text("在历史记录中生成、查看和分享摘要。摘要使用界面语言，并与转写一起保存在该记录目录下。") }
                .listRowBackground(Color.white)
            if let error = model.hintError { Section { Text(error).foregroundStyle(.red) }.listRowBackground(Color.white) }
        }.settingsSurface(title: "AI")
    }

    private func modelPicker(_ title: String, selection: Binding<String>) -> some View {
        NavigationLink {
            Form {
                Section { TextField("模型名称", text: selection).autocorrectionDisabled().textInputAutocapitalization(.never) }
                Section {
                    ForEach(OpenAIChatCompletion.knownModels, id: \.self) { name in
                        Button { selection.wrappedValue = name } label: {
                            HStack { Text(name); Spacer(); if selection.wrappedValue == name { Image(systemName: "checkmark") } }
                        }
                    }
                } footer: { Text("可填写你的 API 账户支持的其他模型名称。服务端决定模型及联网搜索是否可用。") }
            }.settingsSurface(title: title)
        } label: {
            HStack { Text(LocalizedStringKey(title)); Spacer(); Text(OpenAIChatCompletion.modelName(selection.wrappedValue)).foregroundStyle(.secondary).lineLimit(1) }
        }.accessibilityIdentifier("modelPicker.\(title)")
    }

    private var about: some View {
        Form {
            Section {
                LabeledContent("版本", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")
                LabeledContent("语音识别", value: "WhisperKit · Core ML")
            }.listRowBackground(Color.white)
            Section("数据与隐私") {
                Text("语音识别、降噪、翻译和录音保存在此设备上。AI 提示和摘要仅在开启或点击时发送相应文字给 OpenAI。")
                Text("卸载应用会删除本地数据，请先导出重要文字、摘要和录音。")
            }.listRowBackground(Color.white)
        }.settingsSurface(title: "关于 Voiced")
    }
}

/// Stands in for `.pickerStyle(.navigationLink)`: the system picker pushes its own list, which
/// `settingsSurface` cannot restyle, so that page showed the default grey grouped background.
/// This pushes a themed list instead and pops as soon as a choice is made, like the system picker.
private struct ChoicePicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [Value]
    let label: (Value) -> Text

    init(_ title: String, selection: Binding<Value>, options: [Value], label: @escaping (Value) -> Text) {
        self.title = title
        _selection = selection
        self.options = options
        self.label = label
    }

    var body: some View {
        NavigationLink {
            ChoiceList(title: title, selection: $selection, options: options, label: label)
        } label: {
            HStack {
                Text(LocalizedStringKey(title))
                Spacer()
                label(selection).foregroundStyle(.secondary).lineLimit(1)
            }
        }
    }
}

private struct ChoiceList<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [Value]
    let label: (Value) -> Text
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            Section {
                ForEach(options, id: \.self) { option in
                    Button {
                        selection = option
                        dismiss()
                    } label: {
                        HStack {
                            label(option).foregroundStyle(MobileTheme.ink)
                            Spacer()
                            if selection == option {
                                Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(MobileTheme.accent)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selection == option ? .isSelected : [])
                }
            }.listRowBackground(Color.white)
        }.settingsSurface(title: title)
    }
}

/// The working folder's box. A tap anywhere in it puts the cursor at the end, after the default
/// `~/`, so a folder is typed straight on; SwiftUI's field puts it where the tap lands, which in a
/// right-aligned box is usually before the text.
private struct FolderField: UIViewRepresentable {
    @Binding var text: String
    let placeholder: String

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.delegate = context.coordinator
        field.placeholder = placeholder
        field.textAlignment = .right
        field.textColor = .secondaryLabel
        field.font = .preferredFont(forTextStyle: .body)
        field.adjustsFontForContentSizeCategory = true
        field.autocorrectionType = .no
        field.autocapitalizationType = .none
        field.spellCheckingType = .no
        field.keyboardType = .URL
        field.returnKeyType = .done
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .editingChanged)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.text = $text
        if field.text != text { field.text = text }
    }

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var text: Binding<String>
        init(text: Binding<String>) { self.text = text }

        @objc func changed(_ field: UITextField) { text.wrappedValue = field.text ?? "" }

        func textFieldDidBeginEditing(_ field: UITextField) {
            // The tap places the cursor after editing begins; move it once that has happened.
            DispatchQueue.main.async {
                field.selectedTextRange = field.textRange(from: field.endOfDocument, to: field.endOfDocument)
            }
        }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            field.resignFirstResponder()
            return true
        }
    }
}

/// "Send to machine", in Settings and in the sheet the main screen opens (SendToMachineSheet).
extension MobileTranscriber {
    /// Run (true) or Type (false); the wire still carries one of three modes.
    var sendsToClaude: Bool {
        get { sendToMacMode == .claude }
        set {
            // Choosing Type again while already typing keeps the Return switch as it is.
            if newValue { sendToMacMode = .claude } else if sendToMacMode == .claude { sendToMacMode = .type }
        }
    }

    /// Under Type: whether Return follows the typed text.
    var pressesReturn: Bool {
        get { sendToMacMode == .typeAndReturn }
        set { sendToMacMode = newValue ? .typeAndReturn : .type }
    }

    /// The machines found, then those chosen that are away.
    var machineChoices: [String] {
        let names = macLink.availableNames
        return names + sendToMacTargets.filter { !names.contains($0) }
    }

    func isMachineChosen(_ name: String) -> Bool { sendToMacTargets.contains(name) }

    /// Chooses a machine as well as those chosen, or takes it out again.
    func toggleMachine(_ name: String) {
        var targets = sendToMacTargets
        if let index = targets.firstIndex(of: name) { targets.remove(at: index) } else { targets.append(name) }
        sendToMacTargets = targets.sorted()
    }

    /// Where what is sent goes, in a line: the machines chosen, or that none is.
    var machinesLabel: Text {
        guard let first = sendToMacTargets.first else { return Text("未选择电脑") }
        return sendToMacTargets.dropFirst().reduce(machineChoiceLabel(first)) { $0 + Text(verbatim: ", ") + machineChoiceLabel($1) }
    }

    /// A machine choice, with whether a chosen one is away.
    func machineChoiceLabel(_ name: String) -> Text {
        macLink.availableNames.contains(name) ? Text(verbatim: name) : Text(verbatim: name) + Text(verbatim: " · ") + Text("未找到")
    }

    /// Under a machine in the list, in grey: its system and address, as its service says.
    func machineChoiceDetail(_ name: String) -> Text? {
        guard let parts = macLink.machines[name]?.parts, !parts.isEmpty else { return nil }
        return Text(verbatim: parts.joined(separator: " · "))
    }
}

/// "Send to machine" at hand, opened from the main screen's machine button: which machines (one,
/// or several for the same command to go to each), and
/// what it does with what is sent, the same settings as in Settings, on one page with Done.
struct SendToMachineSheet: View {
    @EnvironmentObject private var model: MobileTranscriber
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    // Both choices side by side, rather than a page of their own to go back from.
                    Picker("方式", selection: $model.sendsToClaude) {
                        Text("输入").tag(false)
                        Text("执行").tag(true)
                    }
                    .pickerStyle(.segmented)
                    if model.sendsToClaude {
                        LabeledContent("工作目录") {
                            FolderField(text: $model.claudeFolder, placeholder: AppSettings.defaultClaudeFolder)
                        }
                    } else {
                        Toggle("输入后按回车", isOn: $model.pressesReturn)
                    }
                } header: { Text("方式") }
                    .listRowBackground(Color.white)
                Section {
                    // A tap on a machine chooses it as well, or takes it out again. Choosing leaves
                    // the sheet open, for the settings above.
                    ForEach(model.machineChoices, id: \.self) { name in
                        Button { model.toggleMachine(name) } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    model.machineChoiceLabel(name).foregroundStyle(MobileTheme.ink)
                                    if let detail = model.machineChoiceDetail(name) {
                                        detail.font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                if model.isMachineChosen(name) {
                                    Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(MobileTheme.accent)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: 32)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(model.isMachineChosen(name) ? .isSelected : [])
                    }
                    // None found yet, and none chosen that is away.
                    if model.machineChoices.isEmpty {
                        Text("正在查找…").foregroundStyle(.secondary)
                    }
                } header: { Text("电脑") }
                    .listRowBackground(Color.white)
                    // Close to the list it refreshes, below it.
                    .listSectionSpacing(18)
                Section {
                    Button { model.macLink.refresh() } label: {
                        Label("刷新列表", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .foregroundStyle(MobileTheme.accent)
                }
                .listRowBackground(Color.white)
            }
            .settingsSurface(title: "发送到电脑")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }.fontWeight(.semibold).foregroundStyle(MobileTheme.accent)
                }
            }
        }
        // Half the screen to start with; drawn up for the whole list.
        .presentationDetents([.medium, .large])
    }
}
