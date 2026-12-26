import Foundation

public enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    // Declaration order is the order offered in Settings.
    case english
    case chinese
    case japanese
    case french
    case spanish
    case german

    public var id: String { rawValue }

    /// ISO 639-1 code of the language, used to match the system's preferred languages.
    public var code: String {
        switch self {
        case .english: "en"
        case .chinese: "zh"
        case .japanese: "ja"
        case .french: "fr"
        case .spanish: "es"
        case .german: "de"
        }
    }

    /// The interface language used until the user picks one: the first of the system's preferred
    /// languages the app is translated into, or English when none of them is.
    public static var systemDefault: AppLanguage {
        matching(preferredLanguages: Locale.preferredLanguages)
    }

    /// `preferredLanguages` holds BCP 47 tags in the user's order of preference, such as `zh-Hans-CN`.
    public static func matching(preferredLanguages: [String]) -> AppLanguage {
        for tag in preferredLanguages {
            let code = tag.split(separator: "-").first.map { $0.lowercased() }
            if let language = allCases.first(where: { $0.code == code }) {
                return language
            }
        }
        return .english
    }

    public var nativeName: String {
        switch self {
        case .english: "English"
        case .chinese: "中文"
        case .japanese: "日本語"
        case .french: "Français"
        case .spanish: "Español"
        case .german: "Deutsch"
        }
    }

    /// The language's name in English, for instructions written to an AI service.
    public var englishName: String {
        switch self {
        case .english: "English"
        case .chinese: "Chinese"
        case .japanese: "Japanese"
        case .french: "French"
        case .spanish: "Spanish"
        case .german: "German"
        }
    }
}

public struct AppStrings: Sendable {
    public init(language: AppLanguage) {
        self.language = language
    }
    public let language: AppLanguage

    public var subtitle: String { value("本地实时转写", "ローカルリアルタイム文字起こし", "Local live transcription", "Transcription locale en direct", "Transcripción local en directo", "Lokale Live-Transkription") }
    public var input: String { value("输入", "入力", "Input", "Entrée", "Entrada", "Eingang") }
    public var inputLevel: String { value("当前输入的音量", "現在の入力の音量", "Current input level", "Niveau d'entrée actuel", "Nivel de entrada actual", "Aktueller Eingangspegel") }
    public var denoisedLevel: String { value("降噪后的音量", "ノイズ除去後の音量", "Level after noise reduction", "Niveau après réduction du bruit", "Nivel tras la reducción de ruido", "Pegel nach Rauschunterdrückung") }
    public var inputHint: String { value("可选择 Loopback、BlackHole 或麦克风", "Loopback、BlackHole、マイクに対応", "Use Loopback, BlackHole, or a microphone", "Loopback, BlackHole ou micro", "Loopback, BlackHole o micrófono", "Loopback, BlackHole oder Mikrofon") }
    public var recognitionLanguage: String { value("识别语言", "認識言語", "Recognition language", "Langue de reconnaissance", "Idioma de reconocimiento", "Erkennungssprache") }
    public var recognitionLanguageHint: String { value("选定语言可提高识别精度", "言語を指定すると認識精度が上がります", "Picking a language improves accuracy", "Choisir une langue améliore la précision", "Elegir un idioma mejora la precisión", "Eine feste Sprache verbessert die Genauigkeit") }
    public var recognitionEngine: String { value("识别引擎", "認識エンジン", "Recognition engine", "Moteur de reconnaissance", "Motor de reconocimiento", "Erkennungsmodell") }
    public var engineHelp: String { value("如何选择识别引擎", "認識エンジンの選び方", "Choosing an engine", "Choisir un moteur", "Elegir un motor", "Modell auswählen") }
    public var engineRecommendation: String { value("建议优先使用 Apple Speech，无需加载，但识别时仅支持单一语言，不适合用于多语言交流和翻译。", "Apple Speech の使用をおすすめします。読み込み不要ですが、認識できるのは一度に一つの言語だけなので、多言語の会話や翻訳には向きません。", "Apple Speech is recommended: nothing to load. It recognizes only one language at a time, though, so it does not suit multilingual conversations or translation.", "Apple Speech est recommandé : rien à charger. Il ne reconnaît toutefois qu'une langue à la fois et ne convient donc pas aux conversations multilingues ni à la traduction.", "Se recomienda Apple Speech: no hay nada que cargar. Sin embargo, reconoce un solo idioma a la vez, por lo que no sirve para conversaciones multilingües ni para traducir.", "Apple Speech wird empfohlen: Es muss nichts geladen werden. Es erkennt aber nur eine Sprache auf einmal und eignet sich daher nicht für mehrsprachige Gespräche oder Übersetzung.") }
    public var engineDownloadHint: String { value("每个 Whisper 模型首次选择时下载一次，之后使用本地缓存。", "各 Whisper モデルは初めて選んだときに一度だけダウンロードし、以降はローカルキャッシュを使います。", "Each Whisper model is downloaded once, the first time it is selected, then loaded from the local cache.", "Chaque modèle Whisper est téléchargé une fois, à sa première sélection, puis chargé depuis le cache local.", "Cada modelo Whisper se descarga una vez, la primera vez que se selecciona, y luego se carga desde la caché local.", "Jedes Whisper-Modell wird beim ersten Auswählen einmal geladen und danach aus dem lokalen Cache geladen.") }

    public func engineDescription(_ engine: RecognitionEngine) -> String {
        switch engine {
        case .turbo:
            value("OpenAI 的通用模型，632 MB。响应最快，适合实时字幕和配置较低的 Mac。", "OpenAI の汎用モデル、632 MB。応答が最も速く、リアルタイム字幕や処理性能を抑えたい場合に。", "OpenAI's general model, 632 MB. Fastest responses, for live captions and lower-end Macs.", "Modèle généraliste d'OpenAI, 632 Mo. Réponses les plus rapides, pour les sous-titres en direct et les Mac modestes.", "Modelo general de OpenAI, 632 MB. Respuestas más rápidas, para subtítulos en directo y Macs modestos.", "Allgemeines Modell von OpenAI, 632 MB. Schnellste Antworten, für Live-Untertitel und schwächere Macs.")
        case .accurate:
            value("OpenAI 的完整 Large v3，626 MB。多语言识别更准确，但响应较慢。", "OpenAI の完全版 Large v3、626 MB。多言語の精度が高い分、応答は遅くなります。", "OpenAI's full Large v3, 626 MB. More accurate across languages, slower to respond.", "Large v3 complet d'OpenAI, 626 Mo. Plus précis dans toutes les langues, réponses plus lentes.", "Large v3 completo de OpenAI, 626 MB. Más preciso en todos los idiomas, respuestas más lentas.", "Vollständiges Large v3 von OpenAI, 626 MB. Genauer in allen Sprachen, langsamer.")
        case .medium:
            value("OpenAI 的 Medium，1.5 GB，未量化。比 Large v3 Turbo 体积更大、准确度更低，主要用于在 iPhone 上对比。", "OpenAI の Medium、1.5 GB、非量子化。Large v3 Turbo より大きく精度は低め、主に iPhone での比較用。", "OpenAI's Medium, 1.5 GB, unquantized. Larger and less accurate than Large v3 Turbo; mainly for comparison on iPhone.", "Medium d'OpenAI, 1,5 Go, non quantifié. Plus lourd et moins précis que Large v3 Turbo ; surtout pour comparer sur iPhone.", "Medium de OpenAI, 1,5 GB, sin cuantizar. Más pesado y menos preciso que Large v3 Turbo; sobre todo para comparar en iPhone.", "Medium von OpenAI, 1,5 GB, nicht quantisiert. Größer und ungenauer als Large v3 Turbo; vor allem zum Vergleich auf dem iPhone.")
        case .small:
            value("OpenAI 的 Small，486 MB。加载最快、最省内存，适合 iPhone；准确度明显低于 Large 系列。", "OpenAI の Small、486 MB。読み込みが最も速くメモリも少なく iPhone 向き。精度は Large 系より明らかに低め。", "OpenAI's Small, 486 MB. Loads fastest with the least memory, suited to iPhone; noticeably less accurate than the Large models.", "Small d'OpenAI, 486 Mo. Chargement le plus rapide et mémoire minimale, adapté à l'iPhone ; nettement moins précis que les modèles Large.", "Small de OpenAI, 486 MB. Carga más rápida y menos memoria, apto para iPhone; claramente menos preciso que los modelos Large.", "Small von OpenAI, 486 MB. Lädt am schnellsten mit wenig Speicher, gut fürs iPhone; deutlich ungenauer als die Large-Modelle.")
        case .belleTurbo:
            value("BELLE 团队用中文数据微调的 Large v3 Turbo，1.5 GB。中文词汇更准，英文术语较弱，只适合中文；社区转换的 Core ML 版本。", "BELLE チームが中国語データで微調整した Large v3 Turbo、1.5 GB。中国語の語彙に強く英語の用語には弱い、中国語専用。コミュニティによる Core ML 変換版。", "Large v3 Turbo fine-tuned on Mandarin by the BELLE team, 1.5 GB. Better Chinese vocabulary, weaker English terms; Chinese only. Community Core ML conversion.", "Large v3 Turbo affiné sur le mandarin par l'équipe BELLE, 1,5 Go. Meilleur vocabulaire chinois, termes anglais plus faibles ; chinois uniquement. Conversion Core ML communautaire.", "Large v3 Turbo ajustado para mandarín por el equipo BELLE, 1,5 GB. Mejor vocabulario chino, términos en inglés más débiles; solo chino. Conversión Core ML de la comunidad.", "Von BELLE auf Mandarin feinabgestimmtes Large v3 Turbo, 1,5 GB. Besserer chinesischer Wortschatz, schwächere englische Begriffe; nur Chinesisch. Core-ML-Konvertierung aus der Community.")
        case .kotoba:
            value("Kotoba Technologies 用日本电视语料蒸馏训练的模型，1.5 GB。电视、广播类日语更准、速度快，朗读类略逊于 Large v3；不输出标点，只适合日语；社区转换的 Core ML 版本。", "Kotoba Technologies が日本のテレビ音声で蒸留学習したモデル、1.5 GB。テレビ・放送系の日本語に強く高速ですが、朗読系では Large v3 にやや劣ります。句読点は出力されず、日本語専用。コミュニティによる Core ML 変換版。", "Distilled by Kotoba Technologies on Japanese television speech, 1.5 GB. Better and faster on broadcast Japanese, slightly behind Large v3 on read speech; no punctuation; Japanese only. Community Core ML conversion.", "Distillé par Kotoba Technologies sur de la parole télévisée japonaise, 1,5 Go. Meilleur et plus rapide sur le japonais de diffusion, légèrement derrière Large v3 en lecture ; sans ponctuation ; japonais uniquement. Conversion Core ML communautaire.", "Destilado por Kotoba Technologies con habla de televisión japonesa, 1,5 GB. Mejor y más rápido en japonés de emisiones, algo por detrás de Large v3 en lectura; sin puntuación; solo japonés. Conversión Core ML de la comunidad.", "Von Kotoba Technologies auf japanischer Fernsehsprache destilliert, 1,5 GB. Besser und schneller bei Sendungen, bei vorgelesener Sprache etwas hinter Large v3; keine Zeichensetzung; nur Japanisch. Core-ML-Konvertierung aus der Community.")
        case .apple:
            value("macOS 26 / iOS 26 内置的 Apple 语音识别，在设备上运行。只需系统下载的语言包，几乎瞬间就绪，速度快、占用低。需要指定语言，不能自动检测，也不支持识别提示词。准确度与 Whisper 不同，建议用自己的音频对比。", "macOS 26 / iOS 26 に内蔵された Apple の音声認識で、端末上で動作します。システムが入れる言語パックだけで済み、ほぼ瞬時に準備でき、高速で負荷も軽め。言語の指定が必要で自動検出はできず、認識プロンプトにも対応していません。精度は Whisper と異なるため、手元の音声で比べてください。", "Apple's recognizer built into macOS 26 and iOS 26, running on the device. Needs only a language pack the system installs; ready almost instantly, fast and light. Needs a fixed language, with no automatic detection, and ignores the recognition prompt. Accuracy differs from Whisper, so compare on your own audio.", "La reconnaissance d'Apple intégrée à macOS 26 et iOS 26, exécutée sur l'appareil. Ne demande qu'un pack de langue installé par le système ; prête presque instantanément, rapide et légère. Exige une langue fixe, sans détection automatique, et ignore l'invite de reconnaissance. La précision diffère de Whisper : comparez sur votre propre audio.", "El reconocimiento de Apple integrado en macOS 26 e iOS 26, ejecutado en el dispositivo. Solo necesita un paquete de idioma que instala el sistema; listo casi al instante, rápido y ligero. Requiere un idioma fijo, sin detección automática, e ignora las indicaciones de reconocimiento. La precisión difiere de Whisper: compárala con tu propio audio.", "Die in macOS 26 und iOS 26 eingebaute Spracherkennung von Apple, läuft auf dem Gerät. Braucht nur ein vom System installiertes Sprachpaket; fast sofort bereit, schnell und sparsam. Erfordert eine feste Sprache, keine automatische Erkennung, und ignoriert die Erkennungshinweise. Die Genauigkeit unterscheidet sich von Whisper, also mit eigenem Audio vergleichen.")
        }
    }
    public var interfaceLanguage: String { value("界面语言", "表示言語", "Interface language", "Langue de l'interface", "Idioma de la interfaz", "Sprache der Oberfläche") }
    /// Shown under the language row in English whatever language is active, so the row can
    /// always be found; nil when the interface is already in English.
    public var interfaceLanguageHint: String? { language == .english ? nil : "Language" }
    public var keepWindowOnTop: String { value("窗口置顶", "ウインドウを最前面に固定", "Keep window on top", "Fenêtre toujours visible", "Ventana siempre visible", "Fenster im Vordergrund") }
    public var keepWindowOnTopHint: String { value("切换到其他应用时窗口仍保持在最前面。", "他のアプリに切り替えてもウインドウを前面に表示し続けます。", "The window stays in front when you switch to other apps.", "La fenêtre reste au premier plan quand vous passez à d'autres apps.", "La ventana se mantiene delante al cambiar a otras apps.", "Das Fenster bleibt vorne, wenn du zu anderen Apps wechselst.") }
    public var lineClick: String { value("点击条目", "項目をクリック", "Clicking a row", "Clic sur une ligne", "Clic en una fila", "Klick auf eine Zeile") }
    public var lineClickHint: String {
        value("播放该条的录音，或从那一刻起一直播放下去，或复制该条内容，或用系统语音朗读该条。播放中点击任意条目停止。识别过程中，播放类选项改为复制。",
              "その行の録音を再生する、その時点から続けて再生する、内容をコピーする、またはシステムの音声で読み上げます。再生中はどの行をクリックしても停止。認識中は再生の代わりにコピーします。",
              "Plays the row's own audio, plays the recording on from that row, copies the row's text, or reads it aloud in a system voice. While audio plays, a click on any row stops it. While recognizing, the playing choices copy instead.",
              "Lit l'audio de la ligne, lit l'enregistrement à partir de cette ligne, copie son texte ou le lit à voix haute. Pendant la lecture, un clic sur n'importe quelle ligne l'arrête. Pendant la reconnaissance, les choix de lecture copient.",
              "Reproduce el audio de la fila, reproduce la grabación desde esa fila, copia su texto o lo lee en voz alta. Mientras suena, un clic en cualquier fila la detiene. Durante el reconocimiento, las opciones de reproducción copian.",
              "Spielt das Audio der Zeile ab, spielt die Aufnahme ab dieser Zeile weiter ab, kopiert ihren Text oder liest ihn vor. Während Audio läuft, stoppt ein Klick auf eine beliebige Zeile. Während der Erkennung kopieren die Abspieloptionen.")
    }
    public var copyText: String { value("复制内容", "内容をコピー", "Copy text", "Copier le texte", "Copiar texto", "Text kopieren") }
    public var playRowAudio: String { value("播放本条音频", "この行の音声を再生", "Play row audio", "Lire l'audio de la ligne", "Reproducir audio de la fila", "Audio der Zeile abspielen") }
    public var readRowAloud: String { value("朗读本条", "この行を読み上げ", "Read row aloud", "Lire la ligne à voix haute", "Leer la fila en voz alta", "Zeile vorlesen") }
    public var playFromRow: String { value("从此处播放", "ここから再生", "Play from row", "Lire à partir de la ligne", "Reproducir desde la fila", "Ab dieser Zeile abspielen") }
    public func lineClickActionName(_ action: LineClickAction) -> String {
        switch action {
        case .play: playRowAudio
        case .playFrom: playFromRow
        case .copy: copyText
        case .speak: readRowAloud
        }
    }
    public var timestamp: String { value("时间戳", "タイムスタンプ", "Timestamp", "Horodatage", "Marca de tiempo", "Zeitstempel") }
    public var relativeTime: String { value("相对时间", "相対時間", "Relative", "Relatif", "Relativo", "Relativ") }
    public var currentTime: String { value("当前时间", "現在時刻", "Clock time", "Heure", "Hora", "Uhrzeit") }
    public var showDate: String { value("显示日期", "日付を表示", "Show date", "Afficher la date", "Mostrar fecha", "Datum anzeigen") }
    public var inputGain: String { value("输入增益", "入力ゲイン", "Input boost", "Gain d'entrée", "Ganancia de entrada", "Eingangsverstärkung") }
    public var inputGainHint: String { value("麦克风声音太小时向右调大，太大或失真时向左调小。中间为原始音量。", "マイクの音が小さいときは右へ、大きすぎたり歪むときは左へ。中央が元の音量です。", "Slide right when the microphone is too quiet, left when it is too loud or distorts. The middle leaves it unchanged.", "Glissez vers la droite si le micro est trop faible, vers la gauche s'il est trop fort ou sature. Le milieu laisse le niveau d'origine.", "Desliza a la derecha si el micrófono suena bajo, a la izquierda si suena alto o distorsiona. El centro deja el volumen original.", "Nach rechts, wenn das Mikrofon zu leise ist, nach links, wenn es zu laut ist oder verzerrt. Die Mitte lässt den Pegel unverändert.") }
    public var energyThreshold: String { value("能量阈值", "音量しきい値", "Energy threshold", "Seuil d'énergie", "Umbral de energía", "Energieschwelle") }
    public var energyThresholdHint: String { value("声音低于此值不会识别。调低可捕捉较小的声音，但更容易误触发。", "これより小さい音は認識しません。下げると小さな音も拾いますが誤検出が増えます。", "Sound below this is ignored. Lower it to catch quiet audio at the cost of false triggers.", "Les sons sous ce niveau sont ignorés. Baissez-le pour capter les sons faibles, au risque de faux déclenchements.", "El sonido por debajo de este nivel se ignora. Bájalo para captar audio débil, con más falsos positivos.", "Töne unter diesem Wert werden ignoriert. Senken, um leise Signale zu erfassen, mit mehr Fehlauslösungen.") }
    public var noiseReduction: String { value("降噪", "ノイズ低減", "Noise reduction", "Réduction du bruit", "Reducción de ruido", "Rauschunterdrückung") }
    public var noiseReductionHint: String { value("从输入中减去采集到的背景噪音，再送去识别。", "測定した背景ノイズを入力から差し引いてから認識します。", "Subtracts the measured background noise from the input before recognition.", "Soustrait le bruit de fond mesuré de l'entrée avant la reconnaissance.", "Resta el ruido de fondo medido de la entrada antes del reconocimiento.", "Zieht das gemessene Hintergrundgeräusch vor der Erkennung vom Eingang ab.") }
    public var voiceFilter: String { value("人声过滤", "音声フィルター", "Voice filter", "Filtre vocal", "Filtro de voz", "Stimmfilter") }
    public var voiceFilterHint: String { value("用语音检测模型分辨人声，忽略背景音乐等非语音的声音。首次开启时下载模型（约 1 MB）。", "音声検出モデルで人の声を見分け、BGM などの音声以外の音を無視します。初めてオンにしたときにモデル（約 1 MB）をダウンロードします。", "Tells speech from other sound with a speech detection model, so background music and other non-speech sound is ignored. The model (about 1 MB) is downloaded when first turned on.", "Distingue la parole des autres sons avec un modèle de détection vocale : la musique de fond et les autres sons non vocaux sont ignorés. Le modèle (environ 1 Mo) est téléchargé à la première activation.", "Distingue la voz de otros sonidos con un modelo de detección de voz, de modo que la música de fondo y otros sonidos sin habla se ignoran. El modelo (aprox. 1 MB) se descarga al activarlo por primera vez.", "Unterscheidet Sprache von anderen Geräuschen mit einem Sprachaktivitätsmodell; Hintergrundmusik und andere Nicht-Sprache werden ignoriert. Das Modell (etwa 1 MB) wird beim ersten Einschalten geladen.") }
    public var voiceFilterDownloading: String { value("正在下载语音检测模型…", "音声検出モデルをダウンロード中…", "Downloading the speech detection model…", "Téléchargement du modèle de détection vocale…", "Descargando el modelo de detección de voz…", "Sprachaktivitätsmodell wird geladen…") }
    public var noiseReductionNeedsProfile: String { value("先采集背景噪音。", "まず背景ノイズを測定してください。", "Measure the background noise first.", "Mesurez d'abord le bruit de fond.", "Mide primero el ruido de fondo.", "Zuerst das Hintergrundgeräusch messen.") }
    public var translation: String { value("翻译", "翻訳", "Translation", "Traduction", "Traducción", "Übersetzung") }
    public var translationHint: String { value("把每句话翻译成所选语言，由 macOS 在本机完成，不会上传。首次使用某种语言时系统会提示下载语言包。", "各文を選んだ言語に翻訳します。macOS がこの Mac 上で処理し、送信はしません。初めて使う言語では言語パックのダウンロードを求められます。", "Translates each sentence into the chosen language. macOS does it on this Mac; nothing is sent anywhere. The first use of a language asks to download its language pack.", "Traduit chaque phrase dans la langue choisie. macOS s'en charge sur ce Mac ; rien n'est envoyé. La première utilisation d'une langue demande de télécharger son pack linguistique.", "Traduce cada frase al idioma elegido. macOS lo hace en este Mac; no se envía nada. El primer uso de un idioma pide descargar su paquete de idioma.", "Übersetzt jeden Satz in die gewählte Sprache. macOS erledigt das auf diesem Mac; nichts wird gesendet. Beim ersten Gebrauch einer Sprache wird das Sprachpaket zum Download angeboten.") }
    public var translationUnavailable: String { value("需要 macOS 15 或更高版本。", "macOS 15 以降が必要です。", "Requires macOS 15 or later.", "Nécessite macOS 15 ou ultérieur.", "Requiere macOS 15 o posterior.", "Erfordert macOS 15 oder neuer.") }
    public var translationRules: String { value("翻译规则", "翻訳ルール", "Translation rules", "Règles de traduction", "Reglas de traducción", "Übersetzungsregeln") }
    public var translationRulesHint: String { value("识别到左边的语言时，翻译成右边的语言。从上往下找，用第一条符合的规则。", "左の言語を認識したら右の言語に翻訳します。上から順に、最初に当てはまるルールを使います。", "Speech in the language on the left is translated into the one on the right. The first rule that fits, from the top, is used.", "La parole dans la langue de gauche est traduite dans celle de droite. La première règle qui convient, depuis le haut, s'applique.", "El habla en el idioma de la izquierda se traduce al de la derecha. Se usa la primera regla que encaje, desde arriba.", "Sprache links wird in die Sprache rechts übersetzt. Es gilt die erste passende Regel von oben.") }
    public var anyOtherLanguage: String { value("其他语言", "その他の言語", "Any other", "Autre langue", "Otro idioma", "Andere Sprache") }
    public var addTranslationRule: String { value("添加规则", "ルールを追加", "Add rule", "Ajouter une règle", "Añadir regla", "Regel hinzufügen") }
    public var translationEmphasis: String { value("主要文字", "メインの文字", "Main text", "Texte principal", "Texto principal", "Haupttext") }
    public var translationEmphasisHint: String { value("主要文字用正常大小显示，另一种用灰色小字显示。", "メインの文字は通常の大きさ、もう一方は小さな灰色の文字で表示します。", "The main text is shown at full size, the other in small grey type.", "Le texte principal est affiché en taille normale, l'autre en petits caractères gris.", "El texto principal se muestra a tamaño normal; el otro en letra pequeña gris.", "Der Haupttext erscheint in voller Größe, der andere klein und grau.") }
    public var speechVoice: String { value("朗读声音", "読み上げの声", "Voice", "Voix", "Voz", "Stimme") }
    public var defaultVoice: String { value("默认", "デフォルト", "Default", "Par défaut", "Predeterminada", "Standard") }
    public var previewVoice: String { value("试听", "試聴", "Preview", "Écouter", "Probar", "Anhören") }
    /// Read in this language to try out a voice.
    public var speechSample: String { value("你好，这是朗读译文时使用的声音。", "こんにちは。訳文はこの声で読み上げます。", "Hello, this is the voice translations are read in.", "Bonjour, voici la voix qui lira les traductions.", "Hola, esta es la voz que leerá las traducciones.", "Hallo, mit dieser Stimme werden Übersetzungen vorgelesen.") }
    /// What a voice reads when tried, saying what it is used for.
    public func speechSample(_ speech: SpeechKind) -> String {
        switch speech {
        case .runSummary:
            value("你好，这是朗读 Claude AI 摘要的声音。", "こんにちは。Claude の AI 要約はこの声で読み上げます。", "Hello, this is the voice Claude's AI summaries are read in.",
                  "Bonjour, voici la voix qui lira les résumés IA de Claude.", "Hola, esta es la voz que leerá los resúmenes de IA de Claude.", "Hallo, mit dieser Stimme werden Claudes KI-Zusammenfassungen vorgelesen.")
        case .hint:
            value("你好，这是朗读 AI 提示的声音。", "こんにちは。AI ヒントはこの声で読み上げます。", "Hello, this is the voice AI suggestions are read in.",
                  "Bonjour, voici la voix qui lira les suggestions de l’IA.", "Hola, esta es la voz que leerá las sugerencias de la IA.", "Hallo, mit dieser Stimme werden KI-Vorschläge vorgelesen.")
        case .row:
            value("你好，这是朗读条目的声音。", "こんにちは。行はこの声で読み上げます。", "Hello, this is the voice rows are read in.",
                  "Bonjour, voici la voix qui lira les lignes.", "Hola, esta es la voz que leerá las filas.", "Hallo, mit dieser Stimme werden Zeilen vorgelesen.")
        }
    }
    public var originalText: String { value("原文", "原文", "Original", "Original", "Original", "Original") }
    public var translatedText: String { value("译文", "訳文", "Translation", "Traduction", "Traducción", "Übersetzung") }
    public func translationFailed(_ detail: String) -> String {
        value("翻译失败：\(detail)", "翻訳に失敗：\(detail)", "Translation failed: \(detail)", "Échec de la traduction : \(detail)", "Error de traducción: \(detail)", "Übersetzung fehlgeschlagen: \(detail)")
    }
    public var recognitionPrompt: String { value("识别提示词", "認識プロンプト", "Recognition prompt", "Invite de reconnaissance", "Indicaciones de reconocimiento", "Erkennungshinweise") }
    /// Shown in place of `recognitionPromptHint` while Apple Speech is selected: the system
    /// recognizer takes the terms as contextual strings but, as of macOS 26.5, ignores them.
    public var recognitionPromptUnsupported: String { value("Apple Speech 不支持识别提示词，切换到 Whisper 模型后生效。", "Apple Speech は認識プロンプトに対応していません。Whisper モデルに切り替えると反映されます。", "Apple Speech does not support the recognition prompt; it applies with a Whisper model.", "Apple Speech ne prend pas en charge l'invite de reconnaissance ; elle s'applique avec un modèle Whisper.", "Apple Speech no admite las indicaciones de reconocimiento; se aplican con un modelo Whisper.", "Apple Speech unterstützt keine Erkennungshinweise; sie gelten mit einem Whisper-Modell.") }
    public var recognitionPromptHint: String { value("提示词文件里的词会被优先识别：人名、产品名、术语等，每行一个。下一次识别生效。", "プロンプトファイルに書いた語が優先されます。人名、製品名、専門用語などを 1 行に 1 つ。次の認識から反映されます。", "Words in the prompt file are preferred: names, products, terms, one per line. Applies to the next recording.", "Les mots du fichier de prompt sont privilégiés : noms, produits, termes, un par ligne. Pris en compte à la prochaine reconnaissance.", "Las palabras del archivo de prompt tienen prioridad: nombres, productos, términos, uno por línea. Se aplica en el próximo reconocimiento.", "Wörter in der Prompt-Datei werden bevorzugt: Namen, Produkte, Begriffe, je Zeile eines. Gilt ab der nächsten Erkennung.") }
    public var editPromptFile: String { value("编辑文件", "ファイルを編集", "Edit file", "Modifier le fichier", "Editar archivo", "Datei bearbeiten") }
    public var editPromptFileHint: String { value("用默认文本编辑器打开 ~/.voiced/prompt.txt", "~/.voiced/prompt.txt をデフォルトのテキストエディタで開きます", "Opens ~/.voiced/prompt.txt in the default text editor", "Ouvre ~/.voiced/prompt.txt dans l'éditeur de texte par défaut", "Abre ~/.voiced/prompt.txt en el editor de texto predeterminado", "Öffnet ~/.voiced/prompt.txt im Standard-Texteditor") }
    public var calibrateNoise: String { value("采集背景噪音", "背景ノイズを測定", "Measure background noise", "Mesurer le bruit de fond", "Medir ruido de fondo", "Hintergrundgeräusch messen") }
    public var calibratingNoise: String { value("正在采集，请保持安静…", "測定中。静かにしてください…", "Measuring, please keep quiet…", "Mesure en cours, restez silencieux…", "Midiendo, guarda silencio…", "Messung läuft, bitte leise…") }
    public var calibrateNoiseHint: String { value("保持安静 2 秒：记录背景噪音用于降噪，并把阈值设到噪音之上。", "2 秒間静かにしてください。背景ノイズを記録してノイズ低減に使い、しきい値をノイズの少し上に設定します。", "Keep quiet for 2 seconds: the background noise is recorded for noise reduction and the threshold is set just above it.", "Restez silencieux 2 secondes : le bruit de fond est enregistré pour la réduction du bruit et le seuil placé juste au-dessus.", "Guarda silencio 2 segundos: se registra el ruido de fondo para la reducción de ruido y el umbral se fija justo por encima.", "2 Sekunden leise bleiben: Das Hintergrundgeräusch wird für die Rauschunterdrückung aufgenommen und die Schwelle knapp darüber gesetzt.") }
    public var resetToDefault: String { value("恢复默认", "デフォルトに戻す", "Reset", "Réinitialiser", "Restablecer", "Zurücksetzen") }
    public var recognitionPreview: String { value("识别预览", "認識プレビュー", "Recognition preview", "Aperçu de reconnaissance", "Vista previa", "Erkennungsvorschau") }
    public var recognitionPreviewHint: String { value("用当前设置试听识别效果，不会写入正文。", "現在の設定で認識を試します。本文には追加されません。", "Try recognition with the current settings; nothing is added to the transcript.", "Testez la reconnaissance avec les réglages actuels ; rien n'est ajouté à la transcription.", "Prueba el reconocimiento con los ajustes actuales; no se añade nada a la transcripción.", "Erkennung mit den aktuellen Einstellungen testen; nichts wird ins Transkript übernommen.") }
    public var startPreview: String { value("开始预览", "プレビュー開始", "Start preview", "Lancer l'aperçu", "Iniciar vista previa", "Vorschau starten") }
    public var stopPreview: String { value("停止预览", "プレビュー停止", "Stop preview", "Arrêter l'aperçu", "Detener vista previa", "Vorschau beenden") }
    public var previewListening: String { value("正在聆听，请播放或说话…", "聞き取り中。音声を流すか話してください…", "Listening. Play audio or speak…", "À l'écoute. Lancez un son ou parlez…", "Escuchando. Reproduce audio o habla…", "Höre zu. Audio abspielen oder sprechen…") }
    public var general: String { value("通用", "一般", "General", "Général", "General", "Allgemein") }
    public var aboutVoiced: String { value("关于 Voiced", "Voiced について", "About Voiced", "À propos de Voiced", "Acerca de Voiced", "Über Voiced") }
    public var versionLabel: String { value("版本", "バージョン", "Version", "Version", "Versión", "Version") }
    public var speechRecognitionLabel: String { value("语音识别", "音声認識", "Speech recognition", "Reconnaissance vocale", "Reconocimiento de voz", "Spracherkennung") }
    public var dataAndPrivacy: String { value("数据与隐私", "データとプライバシー", "Data & Privacy", "Données et confidentialité", "Datos y privacidad", "Daten & Datenschutz") }
    /// What stays on the Mac and what leaves it, matching the note in the iOS app.
    public var privacyOnDevice: String {
        value(
            "语音识别、降噪、翻译和录音都在这台 Mac 上完成并保存。AI 提示和摘要仅在开启或点击时，把相应文字发送给 OpenAI。",
            "音声認識、ノイズ除去、翻訳、録音はこの Mac 上で処理・保存されます。AI ヒントと要約は、オンにしたときやクリックしたときだけ、該当するテキストを OpenAI に送信します。",
            "Speech recognition, noise reduction, translation and recordings are processed and kept on this Mac. AI hints and summaries send the relevant text to OpenAI only when turned on or clicked.",
            "La reconnaissance vocale, la réduction du bruit, la traduction et les enregistrements sont traités et conservés sur ce Mac. Les indices et résumés IA n'envoient le texte concerné à OpenAI que lorsqu'ils sont activés ou demandés.",
            "El reconocimiento de voz, la reducción de ruido, la traducción y las grabaciones se procesan y guardan en este Mac. Las pistas y resúmenes de IA envían el texto correspondiente a OpenAI solo cuando se activan o se piden.",
            "Spracherkennung, Rauschunterdrückung, Übersetzung und Aufnahmen werden auf diesem Mac verarbeitet und gespeichert. KI-Hinweise und Zusammenfassungen senden den betreffenden Text nur dann an OpenAI, wenn sie eingeschaltet oder angeklickt werden."
        )
    }
    public var privacyStorage: String {
        value(
            "设置、转写和录音保存在 ~/.voiced 文件夹中。删除 App 不会删除这些数据；删除该文件夹即可全部清除。",
            "設定、文字起こし、録音は ~/.voiced フォルダに保存されます。App を削除してもこれらは残ります。フォルダを削除するとすべて消去されます。",
            "Settings, transcripts and recordings are kept in the ~/.voiced folder. Deleting the app leaves them in place; deleting that folder removes them all.",
            "Les réglages, transcriptions et enregistrements sont conservés dans le dossier ~/.voiced. Supprimer l'app ne les efface pas ; supprimer ce dossier efface tout.",
            "Los ajustes, transcripciones y grabaciones se guardan en la carpeta ~/.voiced. Eliminar la app no los borra; eliminar esa carpeta lo borra todo.",
            "Einstellungen, Transkripte und Aufnahmen liegen im Ordner ~/.voiced. Das Löschen der App entfernt sie nicht; das Löschen dieses Ordners entfernt alles."
        )
    }
    public var audioInput: String { value("音频输入", "オーディオ入力", "Audio Input", "Entrée audio", "Entrada de audio", "Audioeingang") }
    public var recognition: String { value("识别", "認識", "Recognition", "Reconnaissance", "Reconocimiento", "Erkennung") }
    public var settings: String { value("设置", "設定", "Settings", "Réglages", "Ajustes", "Einstellungen") }
    public var close: String { value("关闭", "閉じる", "Close", "Fermer", "Cerrar", "Schließen") }
    public var installCommand: String { value("安装 voiced 命令…", "voiced コマンドをインストール…", "Install ‘voiced’ Command…", "Installer la commande « voiced »…", "Instalar el comando «voiced»…", "Befehl „voiced“ installieren…") }
    public func commandInstalled(at path: String) -> String {
        value("voiced 命令已安装到 \(path)。在终端输入 voiced 打开 Voiced，voiced stop 退出，voiced restart 重新启动。", "voiced コマンドを \(path) にインストールしました。ターミナルで voiced と入力すると Voiced が開き、voiced stop で終了、voiced restart で再起動します。", "The voiced command is installed at \(path). In a terminal, voiced opens Voiced, voiced stop quits it and voiced restart relaunches it.", "La commande voiced est installée dans \(path). Dans un terminal, voiced ouvre Voiced, voiced stop le quitte et voiced restart le relance.", "El comando voiced está instalado en \(path). En una terminal, voiced abre Voiced, voiced stop lo cierra y voiced restart lo reinicia.", "Der Befehl voiced ist unter \(path) installiert. Im Terminal öffnet voiced Voiced, voiced stop beendet es und voiced restart startet es neu.")
    }
    public var commandNeedsAppBundle: String { value("只能从 Voiced.app 安装命令。", "コマンドは Voiced.app からのみインストールできます。", "The command can only be installed from Voiced.app.", "La commande ne peut être installée que depuis Voiced.app.", "El comando solo se puede instalar desde Voiced.app.", "Der Befehl kann nur aus Voiced.app installiert werden.") }
    public func commandInstallFailed(_ detail: String) -> String {
        value("安装失败：\(detail)", "インストールに失敗：\(detail)", "Installation failed: \(detail)", "Échec de l'installation : \(detail)", "Error de instalación: \(detail)", "Installation fehlgeschlagen: \(detail)")
    }
    public var languageChangeHint: String { value("选择会立即生效并自动保存。", "選択内容はすぐに反映され、自動的に保存されます。", "Changes apply immediately and are saved automatically.", "Les changements s'appliquent immédiatement et sont enregistrés.", "Los cambios se aplican de inmediato y se guardan automáticamente.", "Änderungen gelten sofort und werden automatisch gespeichert.") }
    public var detectionLanguages: String { value("检测范围", "検出対象", "Detect among", "Détecter parmi", "Detectar entre", "Erkennen unter") }
    public var detectionLanguagesHint: String { value("自动检测只在这些语言中选择", "自動検出はこの中から言語を選びます", "Auto detect only picks from these", "La détection auto ne choisit que parmi celles-ci", "La detección automática solo elige entre estos", "Die automatische Erkennung wählt nur unter diesen") }
    public var allLanguages: String { value("全部语言", "すべての言語", "All languages", "Toutes les langues", "Todos los idiomas", "Alle Sprachen") }
    public var addDetectionLanguage: String { value("添加语言", "言語を追加", "Add language", "Ajouter une langue", "Añadir idioma", "Sprache hinzufügen") }
    public var automaticDetection: String { value("自动检测", "自動検出", "Auto detect", "Détection auto", "Detección automática", "Automatisch") }
    public var stopRecognition: String { value("停止识别", "認識を停止", "Stop recognition", "Arrêter la reconnaissance", "Detener reconocimiento", "Erkennung beenden") }
    public var startRecognition: String { value("开始识别", "認識を開始", "Start recognition", "Démarrer la reconnaissance", "Iniciar reconocimiento", "Erkennung starten") }
    public var loadingModel: String { value("正在加载模型", "モデルを読み込み中", "Loading model", "Chargement du modèle", "Cargando el modelo", "Modell wird geladen") }
    /// "Loading model 2/3: text decoder" once a component is known; the plain label before that.
    public func loadingModel(_ component: ModelComponent?) -> String {
        guard let component else { return loadingModel }
        let step = "\(component.rawValue + 1)/\(ModelComponent.allCases.count)"
        return value("正在加载模型 \(step)：\(componentName(component))", "モデルを読み込み中 \(step)：\(componentName(component))", "Loading model \(step): \(componentName(component))", "Chargement du modèle \(step) : \(componentName(component))", "Cargando el modelo \(step): \(componentName(component))", "Modell wird geladen \(step): \(componentName(component))")
    }
    public func componentName(_ component: ModelComponent) -> String {
        switch component {
        case .featureExtractor: value("特征提取器", "特徴抽出器", "feature extractor", "extracteur de caractéristiques", "extractor de características", "Merkmalsextraktor")
        case .textDecoder: value("文本解码器", "テキストデコーダー", "text decoder", "décodeur de texte", "decodificador de texto", "Textdecoder")
        case .audioEncoder: value("音频编码器", "音声エンコーダー", "audio encoder", "encodeur audio", "codificador de audio", "Audioencoder")
        }
    }
    /// Why a load can take minutes, shown under the loading bar.
    public var loadingModelHint: String { value("首次加载会为神经网络引擎编译模型，可能需要几分钟；之后再加载只需几秒。", "初回の読み込みでは Neural Engine 向けにモデルをコンパイルするため数分かかることがあります。2 回目以降は数秒です。", "The first load compiles the model for the Neural Engine and can take a few minutes; later loads take seconds.", "Le premier chargement compile le modèle pour le Neural Engine et peut prendre quelques minutes ; les suivants prennent quelques secondes.", "La primera carga compila el modelo para el Neural Engine y puede tardar unos minutos; las siguientes tardan segundos.", "Das erste Laden kompiliert das Modell für die Neural Engine und kann einige Minuten dauern; spätere Ladevorgänge dauern Sekunden.") }
    /// Under the engine menu while the other downloaded models compile in the background.
    public var compilingOtherModels: String { value("正在后台为神经网络引擎编译其他已下载的模型，之后切换到它们只需几秒。", "ダウンロード済みの他のモデルをバックグラウンドで Neural Engine 向けにコンパイルしています。以降の切り替えは数秒で済みます。", "Compiling the other downloaded models for the Neural Engine in the background; switching to them will then take seconds.", "Compilation en arrière-plan des autres modèles téléchargés pour le Neural Engine ; passer à l'un d'eux ne prendra ensuite que quelques secondes.", "Compilando en segundo plano los demás modelos descargados para el Neural Engine; después, cambiar a ellos tardará segundos.", "Die anderen heruntergeladenen Modelle werden im Hintergrund für die Neural Engine kompiliert; der Wechsel dauert danach nur Sekunden.") }
    public func remaining(_ seconds: Int) -> String {
        let clock = String(format: "%d:%02d", seconds / 60, seconds % 60)
        return value("剩余 \(clock)", "残り \(clock)", "Remaining \(clock)", "Restant \(clock)", "Restante \(clock)", "Verbleibend \(clock)")
    }
    /// The loading clock: counting down from how long the last load took when that is known
    /// (`expected`), counting up once the countdown has run out or with nothing to go by.
    public func loadingClock(startedAt: Date, expected: TimeInterval?, now: Date) -> String {
        let elapsed = max(0, now.timeIntervalSince(startedAt))
        if let expected, elapsed < expected {
            return remaining(Int((expected - elapsed).rounded(.up)))
        }
        return self.elapsed(Int(elapsed))
    }
    public func elapsed(_ seconds: Int) -> String {
        let clock = String(format: "%d:%02d", seconds / 60, seconds % 60)
        return value("已用 \(clock)", "経過 \(clock)", "Elapsed \(clock)", "Écoulé \(clock)", "Transcurrido \(clock)", "Vergangen \(clock)")
    }
    public var ready: String { value("就绪", "準備完了", "Ready", "Prêt", "Listo", "Bereit") }
    public var recognizing: String { value("正在识别", "認識中", "Recognizing", "Reconnaissance", "Reconociendo", "Erkennung läuft") }
    public var retry: String { value("重试", "再試行", "Retry", "Réessayer", "Reintentar", "Erneut versuchen") }
    public var results: String { "Voiced" }
    public var copyAll: String { value("复制全部", "すべてコピー", "Copy all", "Tout copier", "Copiar todo", "Alles kopieren") }
    public var copied: String { value("已复制", "コピーしました", "Copied", "Copié", "Copiado", "Kopiert") }
    public var search: String { value("搜索", "検索", "Search", "Rechercher", "Buscar", "Suchen") }
    public var newRecord: String { value("新建", "新規", "New", "Nouveau", "Nuevo", "Neu") }
    public var history: String { value("历史记录", "履歴", "History", "Historique", "Historial", "Verlauf") }
    public var historyHint: String { value("选择一条记录后继续识别", "履歴を選ぶと続きから認識します", "Pick a transcript to keep recognizing into it", "Choisissez une transcription pour continuer à y reconnaître", "Elige una transcripción para seguir reconociendo en ella", "Transkript wählen, um darin weiter zu erkennen") }
    public var historyEmpty: String { value("暂无历史记录", "履歴はまだありません", "No history yet", "Aucun historique", "Sin historial", "Noch kein Verlauf") }
    public var currentRecord: String { value("当前", "現在", "This", "Actuel", "Actual", "Aktuell") }
    public var openFolder: String { value("打开文件夹", "フォルダを開く", "Open folder", "Ouvrir le dossier", "Abrir carpeta", "Ordner öffnen") }
    public var resetAllSettings: String { value("重置所有设置", "すべての設定をリセット", "Reset all settings", "Réinitialiser tous les réglages", "Restablecer todos los ajustes", "Alle Einstellungen zurücksetzen") }
    public var resetAllSettingsHint: String { value("恢复为初次启动时的设置，历史记录和提示词文件不受影响", "初回起動時の設定に戻します。履歴とプロンプトファイルはそのままです", "Restores the first-launch settings; history and the prompt file are kept", "Rétablit les réglages du premier lancement ; l'historique et le fichier d'invite sont conservés", "Restaura los ajustes del primer inicio; el historial y el archivo de indicaciones se conservan", "Stellt die Einstellungen des ersten Starts wieder her; Verlauf und Prompt-Datei bleiben erhalten") }
    public var reset: String { value("重置", "リセット", "Reset", "Réinitialiser", "Restablecer", "Zurücksetzen") }
    public var resetAllSettingsConfirmation: String { value("重置所有设置？", "すべての設定をリセットしますか？", "Reset all settings?", "Réinitialiser tous les réglages ?", "¿Restablecer todos los ajustes?", "Alle Einstellungen zurücksetzen?") }
    public var cancel: String { value("取消", "キャンセル", "Cancel", "Annuler", "Cancelar", "Abbrechen") }
    public var delete: String { value("删除", "削除", "Delete", "Supprimer", "Eliminar", "Löschen") }
    public var copy: String { value("复制", "コピー", "Copy", "Copier", "Copiar", "Kopieren") }
    public var edit: String { value("编辑", "編集", "Edit", "Modifier", "Editar", "Bearbeiten") }
    public var ai: String { "AI" }
    public var openAIAPIKey: String { value("OpenAI API 密钥", "OpenAI API キー", "OpenAI API Key", "Clé API OpenAI", "Clave de API de OpenAI", "OpenAI-API-Schlüssel") }
    public var showAPIKey: String { value("显示密钥", "キーを表示", "Show key", "Afficher la clé", "Mostrar clave", "Schlüssel anzeigen") }
    public var hideAPIKey: String { value("隐藏密钥", "キーを隠す", "Hide key", "Masquer la clé", "Ocultar clave", "Schlüssel verbergen") }
    public var getAPIKey: String { value("获取密钥", "キーを取得", "Get a key", "Obtenir une clé", "Obtener una clave", "Schlüssel holen") }
    public var summarize: String { value("生成摘要", "要約する", "Summarize", "Résumer", "Resumir", "Zusammenfassen") }
    public var summarizing: String { value("正在生成摘要…", "要約中…", "Summarizing…", "Résumé en cours…", "Resumiendo…", "Zusammenfassung läuft…") }
    public var openSummary: String { value("打开摘要", "要約を開く", "Open summary", "Ouvrir le résumé", "Abrir resumen", "Zusammenfassung öffnen") }
    public func summaryFailed(_ detail: String) -> String {
        value("摘要失败：\(detail)", "要約に失敗：\(detail)", "Summary failed: \(detail)", "Échec du résumé : \(detail)", "Error al resumir: \(detail)", "Zusammenfassung fehlgeschlagen: \(detail)")
    }
    public var aiHints: String { value("AI 提示", "AI ヒント", "AI hints", "Indices IA", "Pistas de IA", "KI-Hinweise") }
    public var aiHintsHint: String { value("识别到生僻事物或问题时，在转写列表顶部显示一条 AI 行，读完的时间一到自动消失。只有像是问题或含有生僻词的句子才会发送给 OpenAI", "難しい事柄や質問を認識すると、文字起こしの先頭に AI 行を表示し、読み終わる頃に自動で消えます。質問や難しい語を含みそうな文だけが OpenAI に送信されます", "When a sentence mentions something obscure or asks a question, an AI row appears at the top of the transcript and goes away once it has had time to be read. Only sentences that look like a question or mention an unusual word are sent to OpenAI", "Quand une phrase mentionne un terme rare ou pose une question, une ligne IA apparaît en tête de la transcription et disparaît une fois lue. Seules les phrases qui semblent poser une question ou contenir un mot rare sont envoyées à OpenAI", "Cuando una frase menciona algo poco común o hace una pregunta, aparece una fila de IA al principio de la transcripción que desaparece tras el tiempo de lectura. Solo se envían a OpenAI las frases que parecen una pregunta o contienen una palabra poco común", "Erwähnt ein Satz etwas Ungewöhnliches oder stellt eine Frage, erscheint oben in der Transkription eine KI-Zeile, die nach der Lesezeit verschwindet. Nur Sätze, die nach einer Frage aussehen oder ein ungewöhnliches Wort enthalten, werden an OpenAI gesendet") }
    public var aiHintsNeedsKey: String { value("需要先填写 OpenAI API 密钥", "先に OpenAI API キーを入力してください", "Enter an OpenAI API key first", "Saisissez d'abord une clé API OpenAI", "Introduce primero una clave de API de OpenAI", "Zuerst einen OpenAI-API-Schlüssel eingeben") }
    public var aiModel: String { value("模型", "モデル", "Model", "Modèle", "Modelo", "Modell") }
    public var aiModelHint: String { value("使用的 OpenAI 模型", "使用する OpenAI のモデル", "The OpenAI model used", "Modèle OpenAI utilisé", "Modelo de OpenAI utilizado", "Verwendetes OpenAI-Modell") }
    public var aiSummary: String { value("AI 摘要", "AI 要約", "AI summaries", "Résumés IA", "Resúmenes de IA", "KI-Zusammenfassungen") }
    public var aiSummaryHint: String { value("在历史记录里提供“生成摘要”，整段转写会发送给 OpenAI", "履歴に「要約する」を表示します。文字起こし全体が OpenAI に送信されます", "Offers \"Summarize\" in History; the whole transcript is sent to OpenAI", "Propose « Résumer » dans l'historique ; toute la transcription est envoyée à OpenAI", "Ofrece \"Resumir\" en el historial; toda la transcripción se envía a OpenAI", "Bietet „Zusammenfassen“ im Verlauf an; das ganze Transkript wird an OpenAI gesendet") }
    public var aiHintWebSearch: String { value("联网搜索", "ウェブ検索", "Web search", "Recherche web", "Búsqueda web", "Websuche") }
    public var aiHintWebSearchHint: String { value("允许模型联网查证或查找最新信息。响应更慢、费用更高，且需要支持搜索的模型", "モデルがウェブで確認や最新情報の検索をできるようにします。応答が遅く、費用が高くなり、検索対応モデルが必要です", "Lets the model look things up on the web. Slower, costs more and needs a model with search", "Permet au modèle de chercher sur le web. Plus lent, plus coûteux et réservé aux modèles avec recherche", "Permite al modelo buscar en la web. Más lento, más caro y solo con modelos con búsqueda", "Lässt das Modell im Web nachschlagen. Langsamer, teurer und nur mit suchfähigen Modellen") }
    public func aiHintFailed(_ detail: String) -> String {
        value("AI 提示失败：\(detail)", "AI ヒントに失敗：\(detail)", "AI hint failed: \(detail)", "Échec de l'indice IA : \(detail)", "Error en la pista de IA: \(detail)", "KI-Hinweis fehlgeschlagen: \(detail)")
    }
    public var emptyTitle: String { value("点击麦克风开始识别", "マイクをクリックして認識を開始", "Click the microphone to start", "Cliquez sur le micro pour commencer", "Haz clic en el micrófono para empezar", "Auf das Mikrofon klicken, um zu starten") }
    public var noInput: String { value("未选择输入", "入力が未選択", "No input selected", "Aucune entrée sélectionnée", "Sin entrada seleccionada", "Kein Eingang gewählt") }
    public var chooseInput: String { value("请选择音频输入设备", "音声入力デバイスを選択してください", "Select an audio input device", "Sélectionnez un périphérique d'entrée audio", "Selecciona un dispositivo de entrada de audio", "Audioeingang auswählen") }

    public var searchHistory: String { value("搜索全部历史记录", "すべての履歴を検索", "Search all history", "Rechercher dans tout l'historique", "Buscar en todo el historial", "Gesamten Verlauf durchsuchen") }

    public func matchCount(_ count: Int) -> String {
        value(
            "\(count) 处匹配",
            "\(count) 件一致",
            count == 1 ? "1 match" : "\(count) matches",
            count == 1 ? "1 correspondance" : "\(count) correspondances",
            count == 1 ? "1 coincidencia" : "\(count) coincidencias",
            count == 1 ? "1 Treffer" : "\(count) Treffer"
        )
    }

    public func downloadingModel(_ progress: Double) -> String {
        let percent = Int(progress * 100)
        return value("正在下载模型 \(percent)%", "モデルをダウンロード中 \(percent)%", "Downloading model \(percent)%", "Téléchargement du modèle \(percent) %", "Descargando el modelo \(percent)%", "Modell wird heruntergeladen \(percent)%")
    }

    public func modelLoadFailed(_ detail: String) -> String {
        value("模型加载失败：\(detail)", "モデルの読み込みに失敗：\(detail)", "Model loading failed: \(detail)", "Échec du chargement du modèle : \(detail)", "Error al cargar el modelo: \(detail)", "Modell konnte nicht geladen werden: \(detail)")
    }

    public func recognitionFailed(_ detail: String) -> String {
        value("识别失败：\(detail)", "認識に失敗：\(detail)", "Recognition failed: \(detail)", "Échec de la reconnaissance : \(detail)", "Error de reconocimiento: \(detail)", "Erkennung fehlgeschlagen: \(detail)")
    }

    // MARK: Holds and sending to a machine (macOS)

    /// Under the hold's waveform once let go, while its clip is transcribed.
    public var recognizingClip: String { value("识别中…", "認識中…", "Recognizing…", "Reconnaissance…", "Reconociendo…", "Wird erkannt…") }
    /// The record button's tooltip line about the space bar.
    public var spaceBarHint: String {
        value("空格：开始或停止；按住空格说话，松开后整段识别",
              "スペース：開始・停止。押したまま話すと、離したあとまとめて認識",
              "Space: start or stop. Hold Space to speak, recognized whole when released",
              "Espace : démarrer ou arrêter. Maintenez Espace pour parler, reconnu d’un bloc au relâchement",
              "Espacio: iniciar o detener. Mantén Espacio para hablar; se reconoce entero al soltar",
              "Leertaste: Start oder Stopp. Gedrückt halten zum Sprechen, beim Loslassen als Ganzes erkannt")
    }
    public var sendToMachine: String { value("发送到电脑", "コンピュータに送信", "Send to Machine", "Envoyer à l’ordinateur", "Enviar al ordenador", "An Computer senden") }
    public var speech: String { value("朗读", "読み上げ", "Speech", "Lecture à voix haute", "Lectura en voz alta", "Vorlesen") }
    public var readAloud: String { value("朗读内容", "読み上げる内容", "Read aloud", "Lire à voix haute", "Leer en voz alta", "Vorlesen") }
    public var readAloudHint: String {
        value("用系统语音朗读勾选的内容：新句子的译文、Claude Code 执行结果的 AI 总结、AI 提示。朗读时暂停识别，以免把朗读声当作输入。总结和提示需要 OpenAI API 密钥。",
              "チェックした内容をシステムの音声で読み上げます：新しい文の訳文、Claude Code の実行結果の AI 要約、AI ヒント。読み上げ中は認識を止め、その声を入力として拾わないようにします。要約とヒントには OpenAI API キーが必要です。",
              "Read the checked items aloud in the system voice: translations of new lines, the AI's summary of a finished Claude Code run, and AI suggestions. Recognition pauses while speaking so the voice is not picked up as input. Summaries and suggestions need an OpenAI API key.",
              "Lit à voix haute les éléments cochés : traductions des nouvelles phrases, résumé par l’IA d’une exécution de Claude Code terminée et suggestions de l’IA. La reconnaissance s’interrompt pendant la lecture. Résumés et suggestions nécessitent une clé d’API OpenAI.",
              "Lee en voz alta lo marcado: traducciones de frases nuevas, el resumen de la IA de una ejecución de Claude Code terminada y las sugerencias de la IA. El reconocimiento se pausa mientras habla. Resúmenes y sugerencias necesitan una clave de API de OpenAI.",
              "Liest das Angehakte mit der Systemstimme vor: Übersetzungen neuer Sätze, die KI-Zusammenfassung eines beendeten Claude-Code-Laufs und KI-Vorschläge. Die Erkennung pausiert beim Vorlesen. Zusammenfassungen und Vorschläge brauchen einen OpenAI-API-Schlüssel.")
    }
    public var translationVoices: String { value("翻译声音", "翻訳の声", "Translation voices", "Voix des traductions", "Voces de traducción", "Stimmen für Übersetzungen") }
    /// The heading over the voice that reads `speech` aloud.
    public func voiceHeading(_ speech: SpeechKind) -> String {
        switch speech {
        case .runSummary:
            value("Claude 总结声音", "Claude の要約の声", "Claude summary voice", "Voix du résumé de Claude", "Voz del resumen de Claude", "Stimme für Claude-Zusammenfassung")
        case .hint:
            value("AI 提示声音", "AI ヒントの声", "AI suggestion voice", "Voix des suggestions de l’IA", "Voz de las sugerencias de la IA", "Stimme für KI-Vorschläge")
        case .row:
            value("朗读条目声音", "行の読み上げの声", "Row reading voice", "Voix de lecture des lignes", "Voz de lectura de filas", "Stimme zum Vorlesen von Zeilen")
        }
    }
    /// Under the AI voices: how the language is chosen.
    public var aiVoiceHint: String {
        value("AI 会用你说话的语言回答。朗读时识别回答的语言，用你为该语言添加的声音；没有添加的语言用系统默认声音。",
              "AI は話した言語で答えます。読み上げるときは答えの言語を判別し、その言語に追加した声を使います。追加していない言語はシステムの既定の声で読みます。",
              "The AI answers in the language you speak. When reading aloud, the answer's language is detected and the voice you added for it is used; other languages use the system default voice.",
              "L’IA répond dans la langue parlée. À la lecture, la langue de la réponse est détectée et la voix ajoutée pour elle est utilisée ; les autres langues utilisent la voix par défaut.",
              "La IA responde en el idioma en que hablas. Al leer, se detecta el idioma de la respuesta y se usa la voz que añadiste para él; los demás idiomas usan la voz predeterminada.",
              "Die KI antwortet in der gesprochenen Sprache. Beim Vorlesen wird die Sprache der Antwort erkannt und die dafür hinzugefügte Stimme verwendet; andere Sprachen nutzen die Standardstimme.")
    }
    public var rowVoiceHint: String {
        value("用于长按菜单中的“朗读本条”，以及“点击条目”设为朗读时。按这一条显示的文字的语言选用声音；没有添加的语言用系统默认声音。",
              "長押しメニューの「この行を読み上げ」と、「項目をクリック」を読み上げにしたときに使います。行に表示された文の言語で声を選び、追加していない言語はシステムの既定の声で読みます。",
              "Used by Read row aloud in a row's menu, and when Clicking a row is set to read aloud. The voice is picked by the language of the row's text; languages not added use the system default voice.",
              "Utilisée par « Lire la ligne à voix haute » dans le menu d’une ligne, et quand le clic sur une ligne lit à voix haute. La voix suit la langue du texte ; les langues non ajoutées utilisent la voix par défaut.",
              "Se usa en «Leer la fila en voz alta» del menú de una fila y cuando el clic en una fila lee en voz alta. La voz sigue el idioma del texto; los idiomas no añadidos usan la voz predeterminada.",
              "Für „Zeile vorlesen“ im Menü einer Zeile und wenn ein Klick auf eine Zeile vorliest. Die Stimme richtet sich nach der Sprache des Texts; nicht hinzugefügte Sprachen nutzen die Standardstimme.")
    }
    public var addVoiceLanguage: String { value("添加语言", "言語を追加", "Add language", "Ajouter une langue", "Añadir idioma", "Sprache hinzufügen") }
    public var lockAIHintLanguage: String { value("锁定 AI 提示语言", "AI ヒントの言語を固定", "Lock AI hint language", "Verrouiller la langue des indices IA", "Fijar el idioma de las pistas de IA", "Sprache der KI-Hinweise festlegen") }
    public var lockAIHintLanguageHint: String {
        value("关闭时 AI 用你说话的语言回答。打开后 AI 提示和 Claude 总结都用所选语言。",
              "オフのときは話した言語で答えます。オンにすると AI ヒントと Claude の要約を選んだ言語で書きます。",
              "Off, the AI answers in the language you speak. On, AI hints and Claude summaries are written in the chosen language.",
              "Désactivé, l’IA répond dans la langue parlée. Activé, indices IA et résumés de Claude sont rédigés dans la langue choisie.",
              "Desactivado, la IA responde en el idioma en que hablas. Activado, las pistas de IA y los resúmenes de Claude se escriben en el idioma elegido.",
              "Aus: Die KI antwortet in der gesprochenen Sprache. An: KI-Hinweise und Claude-Zusammenfassungen werden in der gewählten Sprache verfasst.")
    }
    public var aiHintLanguage: String { value("AI 提示语言", "AI ヒントの言語", "AI hint language", "Langue des indices IA", "Idioma de las pistas de IA", "Sprache der KI-Hinweise") }
    /// Under the AI voices while the AI's language is locked to `language`.
    public func aiVoiceLockedHint(_ language: String) -> String {
        value("AI 提示语言已锁定为\(language)，可在 AI 设置中更改。",
              "AI ヒントの言語は\(language)に固定されています。AI の設定で変更できます。",
              "The AI hint language is locked to \(language); you can change it in AI settings.",
              "La langue des indices IA est verrouillée sur \(language) ; modifiable dans les réglages IA.",
              "El idioma de las pistas de IA está fijado en \(language); puedes cambiarlo en los ajustes de IA.",
              "Die Sprache der KI-Hinweise ist auf \(language) festgelegt; änderbar in den KI-Einstellungen.")
    }
    public var claudeSummary: String { value("Claude 总结", "Claude の要約", "Claude summary", "Résumé de Claude", "Resumen de Claude", "Claude-Zusammenfassung") }
    public var aiSuggestion: String { value("AI 提示", "AI ヒント", "AI suggestion", "Suggestion de l’IA", "Sugerencia de la IA", "KI-Vorschlag") }
    public var sendToMachineFooter: String {
        value("按住录音键或空格说话，松开后识别为发给电脑的命令，再点一下录音键发送。电脑上需要运行 voiced 服务。",
              "録音ボタンかスペースを押したまま話すと、離したあとコンピュータへのコマンドとして認識されます。もう一度録音ボタンを押すと送信します。コンピュータで voiced サービスが動いている必要があります。",
              "Hold the record button or Space and speak: when released, it becomes a command for the machine. Click the record button again to send it. The machine must be running the voiced service.",
              "Maintenez le bouton d’enregistrement ou Espace et parlez : au relâchement, cela devient une commande pour l’ordinateur. Cliquez à nouveau sur le bouton pour l’envoyer. Le service voiced doit tourner sur l’ordinateur.",
              "Mantén el botón de grabar o Espacio y habla: al soltar se convierte en un comando para el ordenador. Haz clic de nuevo en el botón para enviarlo. El ordenador debe ejecutar el servicio voiced.",
              "Aufnahmetaste oder Leertaste gedrückt halten und sprechen: Beim Loslassen wird daraus ein Befehl für den Computer. Erneut auf die Aufnahmetaste klicken, um ihn zu senden. Auf dem Computer muss der Dienst voiced laufen.")
    }
    public var sendMethod: String { value("方式", "方法", "Method", "Méthode", "Método", "Methode") }
    public var sendTypes: String { value("输入", "入力", "Type", "Saisir", "Escribir", "Eingeben") }
    public var sendRuns: String { value("执行", "実行", "Run", "Exécuter", "Ejecutar", "Ausführen") }
    public var workingFolder: String { value("工作目录", "作業フォルダ", "Working folder", "Dossier de travail", "Carpeta de trabajo", "Arbeitsordner") }
    public var pressReturnAfterTyping: String { value("输入后按回车", "入力後に Return を押す", "Press Return after typing", "Appuyer sur Retour après la saisie", "Pulsar Intro después de escribir", "Nach dem Eingeben Return drücken") }
    public var machines: String { value("电脑", "コンピュータ", "Machine", "Ordinateur", "Ordenador", "Computer") }
    public var refreshList: String { value("刷新列表", "リストを更新", "Refresh list", "Actualiser la liste", "Actualizar lista", "Liste aktualisieren") }
    public var noMachineChosen: String { value("未选择电脑", "コンピュータ未選択", "No machine chosen", "Aucun ordinateur choisi", "Ningún equipo elegido", "Kein Computer gewählt") }
    public var searchingMachines: String { value("正在查找…", "検索中…", "Searching…", "Recherche…", "Buscando…", "Suche…") }
    public var machineNotFound: String { value("未找到", "見つかりません", "Not found", "Introuvable", "No encontrado", "Nicht gefunden") }
    public var discardCommand: String { value("取消发送", "送信をやめる", "Discard", "Abandonner l’envoi", "Descartar", "Verwerfen") }
    public var sendCommand: String { value("发送到电脑", "コンピュータに送信", "Send to machine", "Envoyer à l’ordinateur", "Enviar al ordenador", "An Computer senden") }
    public var sentToMachine: String { value("已发送到电脑", "コンピュータに送信しました", "Sent to machine", "Envoyé à l’ordinateur", "Enviado al ordenador", "An Computer gesendet") }
    public var notSentToMachine: String { value("未连接电脑，未发送", "コンピュータに未接続のため未送信", "No machine connected, not sent", "Aucun ordinateur connecté, non envoyé", "Ningún ordenador conectado; no enviado", "Kein Computer verbunden, nicht gesendet") }
    public var done: String { value("完成", "完了", "Done", "OK", "Listo", "Fertig") }

    // MARK: Claude Code runs (macOS)

    public var runQueued: String { value("排队中", "待機中", "Queued", "En attente", "En cola", "In Warteschlange") }
    public var runWaitingApproval: String { value("等待批准", "承認待ち", "Waiting for approval", "En attente d’autorisation", "Esperando aprobación", "Wartet auf Freigabe") }
    public func runUsingTool(_ name: String) -> String {
        value("正在使用 \(name)", "\(name) を使用中", "Using \(name)", "Utilise \(name)", "Usando \(name)", "Verwendet \(name)")
    }
    public var runThinking: String { value("正在思考", "考え中", "Thinking", "Réflexion", "Pensando", "Denkt nach") }
    public var runDone: String { value("已完成", "完了", "Done", "Terminé", "Terminado", "Fertig") }
    public var runFailed: String { value("执行失败", "実行に失敗", "Failed", "Échec", "Falló", "Fehlgeschlagen") }
    public var runStopped: String { value("已停止", "停止しました", "Stopped", "Arrêté", "Detenido", "Gestoppt") }
    public var runStop: String { value("停止", "停止", "Stop", "Arrêter", "Detener", "Stoppen") }
    public var runDeny: String { value("拒绝", "拒否", "Deny", "Refuser", "Denegar", "Ablehnen") }
    public var runAllow: String { value("允许", "許可", "Allow", "Autoriser", "Permitir", "Erlauben") }
    public var runTitle: String { value("执行过程", "実行の経過", "Run", "Exécution", "Ejecución", "Ausführung") }
    public func runTurns(_ count: Int) -> String {
        value("\(count) 轮", "\(count) ターン", "\(count) turns", "\(count) tours", "\(count) turnos", "\(count) Runden")
    }

    private func value(
        _ chinese: String, _ japanese: String, _ english: String,
        _ french: String, _ spanish: String, _ german: String
    ) -> String {
        switch language {
        case .chinese: chinese
        case .japanese: japanese
        case .english: english
        case .french: french
        case .spanish: spanish
        case .german: german
        }
    }
}
