import XCTest
@testable import VoicedCore

final class AppSettingsTests: XCTestCase {
    private var directory: URL!
    private var fileURL: URL!

    override func setUp() {
        super.setUp()
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoicedTests.Settings.\(UUID().uuidString)", isDirectory: true)
        fileURL = directory.appendingPathComponent("settings.json")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: directory)
        super.tearDown()
    }

    func testSeveralMachinesCanBeSentToAndOneIsStoredAsItsName() throws {
        let settings = AppSettings(fileURL: fileURL)
        XCTAssertEqual(settings.phoneInputMacs, [], "automatic by default")
        settings.phoneInputMacs = ["mini", "air", "mini"]
        XCTAssertEqual(AppSettings(fileURL: fileURL).phoneInputMacs, ["air", "mini"])
        settings.phoneInputMacs = ["air"]
        let stored = try JSONSerialization.jsonObject(with: Data(contentsOf: fileURL)) as? [String: Any]
        XCTAssertEqual(stored?["phoneInputMac"] as? String, "air", "as before several could be chosen")
        XCTAssertEqual(AppSettings(fileURL: fileURL).phoneInputMacs, ["air"])
        settings.phoneInputMacs = []
        XCTAssertEqual(AppSettings(fileURL: fileURL).phoneInputMacs, [])
    }

    func testAIHintLanguageLockIsOffByDefaultAndKeepsItsChoice() {
        let settings = AppSettings(fileURL: fileURL)
        XCTAssertFalse(settings.aiHintLanguageLocked)
        XCTAssertNil(settings.aiHintLanguage)
        settings.aiHintLanguage = .japanese
        settings.aiHintLanguageLocked = true
        settings.aiHintLanguageLocked = false
        let reloaded = AppSettings(fileURL: fileURL)
        XCTAssertFalse(reloaded.aiHintLanguageLocked)
        XCTAssertEqual(reloaded.aiHintLanguage, .japanese, "unlocking keeps the language for next time")
    }

    func testAIVoiceLanguagesAreTheOnesAdded() {
        let settings = AppSettings(fileURL: fileURL)
        XCTAssertEqual(settings.voiceLanguages(for: .runSummary), [])
        settings.setVoice(nil, for: .runSummary, language: "ja")
        settings.setVoice("v-en", for: .runSummary, language: "en")
        let reloaded = AppSettings(fileURL: fileURL)
        XCTAssertEqual(reloaded.voiceLanguages(for: .runSummary), ["en", "ja"])
        XCTAssertNil(reloaded.voice(for: .runSummary, language: "ja"), "added with the default voice")
        XCTAssertEqual(reloaded.voiceLanguages(for: .hint), [])
        reloaded.removeVoice(for: .runSummary, language: "ja")
        XCTAssertEqual(AppSettings(fileURL: fileURL).voiceLanguages(for: .runSummary), ["en"])
    }

    func testAIVoicesTakeAnyLanguageCode() {
        let settings = AppSettings(fileURL: fileURL)
        settings.setVoice("v-ko", for: .hint, language: "ko")
        XCTAssertEqual(AppSettings(fileURL: fileURL).voice(for: .hint, language: "ko"), "v-ko")
        XCTAssertEqual(SpokenLanguage.name(of: "ko", in: .english), "Korean")
        XCTAssertEqual(SpokenLanguage.name(of: "zh", in: .chinese), AppLanguage.chinese.nativeName)
    }

    func testSpokenLanguageIsDetectedFromText() {
        XCTAssertEqual(SpokenLanguage.code(of: "これはテストの文章です。今日はいい天気ですね。"), "ja")
        XCTAssertEqual(SpokenLanguage.code(of: "这是一个用来测试的中文句子，今天天气很好。"), "zh")
        XCTAssertEqual(SpokenLanguage.code(of: "This is an English sentence used for testing."), "en")
    }

    func testAIVoicesAreKeptApartByKindAndLanguage() {
        let settings = AppSettings(fileURL: fileURL)
        settings.setVoice("summary-ja", for: .runSummary, language: "ja")
        settings.setVoice("hint-ja", for: .hint, language: "ja")
        settings.setVoice("hint-en", for: .hint, language: "en")
        let reloaded = AppSettings(fileURL: fileURL)
        XCTAssertEqual(reloaded.voice(for: .runSummary, language: "ja"), "summary-ja")
        XCTAssertEqual(reloaded.voice(for: .hint, language: "ja"), "hint-ja")
        XCTAssertEqual(reloaded.voice(for: .hint, language: "en"), "hint-en")
        XCTAssertNil(reloaded.voice(for: .runSummary, language: "en"))
        XCTAssertEqual(reloaded.speechVoices, [:])
        reloaded.setVoice(nil, for: .hint, language: "ja")
        XCTAssertNil(AppSettings(fileURL: fileURL).voice(for: .hint, language: "ja"))
    }

    func testDefaultsWhenNothingIsStored() {
        let settings = AppSettings(fileURL: fileURL)

        XCTAssertEqual(settings.appLanguage, AppLanguage.systemDefault)
        XCTAssertEqual(settings.recognitionLanguage, .automatic)
        XCTAssertEqual(settings.recognitionEngine, .platformDefault)
        XCTAssertEqual(settings.timestampMode, .current)
        XCTAssertTrue(settings.showTimestampDate)
        XCTAssertFalse(settings.noiseReduction)
        XCTAssertTrue(settings.keepWindowOnTop)
        XCTAssertEqual(settings.lineClickAction, .copy)
        XCTAssertFalse(settings.translation)
        XCTAssertNil(settings.translationLanguage, "the interface language stands in until one is picked")
        XCTAssertEqual(settings.translationEmphasis, .original)
        XCTAssertFalse(settings.speakTranslation)
        XCTAssertEqual(settings.speechVoices, [:])
        XCTAssertNil(settings.translationRules, "the old target language stands in until rules are saved")
        XCTAssertEqual(settings.speechEnergyFloor, LiveTranscriber.defaultSpeechEnergyFloor)
        XCTAssertNil(settings.openAIAPIKey)
        XCTAssertFalse(settings.aiHints)
        XCTAssertEqual(settings.aiHintModel, OpenAIChatCompletion.defaultModel)
        XCTAssertFalse(settings.aiHintWebSearch)
        XCTAssertTrue(settings.aiSummary)
        XCTAssertEqual(settings.summaryModel, OpenAIChatCompletion.defaultModel)
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path), "reading must not create the file")
    }

    func testOpenAIAPIKeyIsTrimmedAndEmptyMeansNone() throws {
        let settings = AppSettings(fileURL: fileURL)

        settings.openAIAPIKey = "  sk-test-123\n"
        XCTAssertEqual(AppSettings(fileURL: fileURL).openAIAPIKey, "sk-test-123")
        XCTAssertEqual(try storedValue("openAIAPIKey") as? String, "sk-test-123")

        settings.openAIAPIKey = "   "
        XCTAssertNil(AppSettings(fileURL: fileURL).openAIAPIKey)
        XCTAssertNil(try storedValue("openAIAPIKey"), "a blank key is removed rather than stored")
    }

    func testModelNamesAreTrimmedAndTheDefaultIsNotStored() throws {
        let settings = AppSettings(fileURL: fileURL)

        settings.aiHintModel = "  gpt-5.6-terra \n"
        settings.summaryModel = "gpt-6-sol"
        XCTAssertEqual(AppSettings(fileURL: fileURL).aiHintModel, "gpt-5.6-terra")
        XCTAssertEqual(AppSettings(fileURL: fileURL).summaryModel, "gpt-6-sol")
        XCTAssertEqual(try storedValue("aiHintModel") as? String, "gpt-5.6-terra")

        settings.aiHintModel = "   "
        settings.summaryModel = OpenAIChatCompletion.defaultModel
        XCTAssertEqual(AppSettings(fileURL: fileURL).aiHintModel, OpenAIChatCompletion.defaultModel)
        XCTAssertNil(try storedValue("aiHintModel"), "a blank name is removed rather than stored")
        XCTAssertNil(try storedValue("summaryModel"), "the default name is not stored")
    }

    func testDetectionLanguagesDefaultToNoneAndDropUnknownCodes() throws {
        let settings = AppSettings(fileURL: fileURL)
        XCTAssertEqual(settings.detectionLanguages, [], "none listed means every language")

        settings.detectionLanguages = ["zh", "en"]
        XCTAssertEqual(AppSettings(fileURL: fileURL).detectionLanguages, ["zh", "en"], "the listed order is kept")

        settings.detectionLanguages = ["ja", "xx", "ja"]
        XCTAssertEqual(AppSettings(fileURL: fileURL).detectionLanguages, ["ja"])

        settings.detectionLanguages = RecognitionLanguage.detectable.compactMap(\.code).reversed()
        XCTAssertEqual(AppSettings(fileURL: fileURL).detectionLanguages, [], "listing every language is the same as none")

        settings.detectionLanguages = []
        XCTAssertNil(try storedValue("detectionLanguages"))
    }

    func testCompiledEnginesAreRecordedPerOSBuild() throws {
        let settings = AppSettings(fileURL: fileURL)
        XCTAssertEqual(settings.compiledEngines(for: "25F84"), [])

        settings.markCompiled(.belleTurbo, for: "25F84")
        settings.markCompiled(.turbo, for: "25F84")
        settings.markCompiled(.turbo, for: "25F84")
        XCTAssertEqual(AppSettings(fileURL: fileURL).compiledEngines(for: "25F84"), [.belleTurbo, .turbo])
        XCTAssertEqual(try storedValue("compiledModels") as? [String: [String]], ["25F84": ["belleTurbo", "turbo"]], "stored once each, in a stable order")

        // A macOS update throws the system's compiled programs away, so the record starts over.
        XCTAssertEqual(settings.compiledEngines(for: "26A100"), [])
        settings.markCompiled(.kotoba, for: "26A100")
        XCTAssertEqual(AppSettings(fileURL: fileURL).compiledEngines(for: "26A100"), [.kotoba])
        XCTAssertEqual(try storedValue("compiledModels") as? [String: [String]], ["26A100": ["kotoba"]], "the old build's record is dropped")
        XCTAssertFalse(OSBuild.current.isEmpty)
    }

    func testResetForgetsEveryPreference() throws {
        let settings = AppSettings(fileURL: fileURL)
        settings.keepWindowOnTop = false
        settings.recognitionEngine = .accurate
        settings.detectionLanguages = ["zh"]
        settings.aiHints = true
        settings.aiHintWebSearch = true
        XCTAssertTrue(AppSettings(fileURL: fileURL).aiHints)

        settings.reset()

        let reread = AppSettings(fileURL: fileURL)
        XCTAssertTrue(reread.keepWindowOnTop)
        XCTAssertEqual(reread.recognitionEngine, .platformDefault)
        XCTAssertFalse(reread.aiHints)
        XCTAssertFalse(reread.aiHintWebSearch)
        XCTAssertEqual(reread.detectionLanguages, [])
        let object = try JSONSerialization.jsonObject(with: Data(contentsOf: fileURL)) as? [String: Any]
        XCTAssertEqual(object?.isEmpty, true)
    }

    func testSpeechEnergyFloorRoundTripsAndClamps() throws {
        let settings = AppSettings(fileURL: fileURL)

        settings.speechEnergyFloor = 0.01
        XCTAssertEqual(AppSettings(fileURL: fileURL).speechEnergyFloor, 0.01, accuracy: 0.0001)
        XCTAssertEqual(try storedValue("speechEnergyFloor") as? Double ?? 0, 0.01, accuracy: 0.0001)

        settings.speechEnergyFloor = 5
        XCTAssertEqual(settings.speechEnergyFloor, LiveTranscriber.speechEnergyFloorRange.upperBound)
    }

    func testValuesRoundTrip() {
        let settings = AppSettings(fileURL: fileURL)

        settings.appLanguage = .japanese
        settings.recognitionLanguage = RecognitionLanguage.choice(id: "ja")
        settings.recognitionEngine = .accurate
        settings.timestampMode = .relative
        settings.showTimestampDate = false
        settings.keepWindowOnTop = false
        settings.lineClickAction = .play
        settings.translation = true
        settings.translationLanguage = .german
        settings.translationEmphasis = .translation
        settings.speakTranslation = true
        settings.speechVoices = ["zh": "com.apple.voice.compact.zh-TW.Meijia"]
        settings.translationRules = [
            TranslationRule(source: .chinese, target: .japanese),
            TranslationRule(source: nil, target: .english),
        ]

        let reloaded = AppSettings(fileURL: fileURL)
        XCTAssertEqual(reloaded.appLanguage, .japanese)
        XCTAssertEqual(reloaded.recognitionLanguage.code, "ja")
        XCTAssertEqual(reloaded.recognitionEngine, .accurate)
        XCTAssertEqual(reloaded.timestampMode, .relative)
        XCTAssertFalse(reloaded.showTimestampDate)
        XCTAssertFalse(reloaded.keepWindowOnTop)
        XCTAssertEqual(reloaded.lineClickAction, .play)
        XCTAssertTrue(reloaded.translation)
        XCTAssertEqual(reloaded.translationLanguage, .german)
        XCTAssertEqual(reloaded.translationEmphasis, .translation)
        XCTAssertTrue(reloaded.speakTranslation)
        XCTAssertEqual(reloaded.speechVoices, ["zh": "com.apple.voice.compact.zh-TW.Meijia"])
        XCTAssertEqual(reloaded.translationRules?.map(\.source), [.chinese, nil])
        XCTAssertEqual(reloaded.translationRules?.map(\.target), [.japanese, .english])
    }

    func testStorageKeysAreStable() throws {
        let settings = AppSettings(fileURL: fileURL)
        settings.appLanguage = .english
        settings.recognitionLanguage = RecognitionLanguage.choice(id: "zh")
        settings.recognitionEngine = .accurate
        settings.timestampMode = .relative
        settings.showTimestampDate = true
        settings.noiseReduction = false
        settings.keepWindowOnTop = true
        settings.lineClickAction = .play
        settings.translation = true
        settings.translationLanguage = .chinese
        settings.translationEmphasis = .translation
        settings.speakTranslation = true

        XCTAssertEqual(try storedValue("appLanguage") as? String, "english")
        XCTAssertEqual(try storedValue("lineClickAction") as? String, "play")
        XCTAssertEqual(try storedValue("translation") as? Bool, true)
        XCTAssertEqual(try storedValue("translationLanguage") as? String, "chinese")
        XCTAssertEqual(try storedValue("translationEmphasis") as? String, "translation")
        XCTAssertEqual(try storedValue("speakTranslation") as? Bool, true)
        XCTAssertEqual(try storedValue("noiseReduction") as? Bool, false)
        XCTAssertEqual(try storedValue("recognitionLanguage") as? String, "zh")
        XCTAssertEqual(try storedValue("recognitionEngine") as? String, "accurate")
        XCTAssertEqual(try storedValue("timestampMode") as? String, "relative")
        XCTAssertEqual(try storedValue("showTimestampDate") as? Bool, true)
        XCTAssertEqual(try storedValue("keepWindowOnTop") as? Bool, true)
    }

    func testUnknownStoredValuesFallBackToDefaults() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(#"{"appLanguage": "klingon", "recognitionLanguage": "xx", "translationLanguage": "klingon", "translationEmphasis": "both", "lineClickAction": "sing"}"#.utf8).write(to: fileURL)

        let settings = AppSettings(fileURL: fileURL)
        XCTAssertEqual(settings.appLanguage, AppLanguage.systemDefault)
        XCTAssertEqual(settings.recognitionLanguage, .automatic)
        XCTAssertNil(settings.translationLanguage)
        XCTAssertEqual(settings.translationEmphasis, .original)
        XCTAssertEqual(settings.lineClickAction, .copy)
    }

    func testCorruptFileFallsBackToDefaults() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: fileURL)

        XCTAssertEqual(AppSettings(fileURL: fileURL).recognitionEngine, .platformDefault)
    }

    func testLegacyDefaultsAreImportedOnce() {
        let suiteName = "VoicedTests.AppSettings.Legacy"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }
        defaults.set("japanese", forKey: "appLanguage")
        defaults.set("accurate", forKey: "recognitionEngine")
        defaults.set(true, forKey: "showTimestampDate")
        defaults.set(0.005, forKey: "speechEnergyFloor")

        AppSettings.importLegacyDefaults(defaults, into: fileURL)

        let settings = AppSettings(fileURL: fileURL)
        XCTAssertEqual(settings.appLanguage, .japanese)
        XCTAssertEqual(settings.recognitionEngine, .accurate)
        XCTAssertTrue(settings.showTimestampDate)
        XCTAssertEqual(settings.speechEnergyFloor, 0.005, accuracy: 0.0001)
        XCTAssertEqual(settings.timestampMode, .current, "keys missing from the defaults keep their default")

        // Once the file exists the defaults are no longer consulted.
        defaults.set("english", forKey: "appLanguage")
        AppSettings.importLegacyDefaults(defaults, into: fileURL)
        XCTAssertEqual(AppSettings(fileURL: fileURL).appLanguage, .japanese)
    }

    func testNothingToImportCreatesNoFile() {
        let suiteName = "VoicedTests.AppSettings.Empty"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)

        AppSettings.importLegacyDefaults(defaults, into: fileURL)

        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    private func storedValue(_ key: String) throws -> Any? {
        let object = try JSONSerialization.jsonObject(with: Data(contentsOf: fileURL)) as? [String: Any]
        return object?[key]
    }
}
