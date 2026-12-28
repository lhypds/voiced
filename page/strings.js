import { useEffect, useState } from "react";
import meta from "./meta.json";

// The page has three parts — purpose, features, how to use. Features are in
// the order Figures.jsx draws them: one picture per entry.
const STRINGS = {
  en: {
    title: meta.seo.title,
    tagline: "What is said becomes text as it is said, on your own Mac.",
    lede: "Voiced is a native macOS app that listens to a microphone or any other audio input and writes down what it hears, sentence by sentence, with timestamps. Recognition runs on the Mac with Whisper models, so the audio and the transcript never leave it.",
    open: "Get Voiced on GitHub",
    purposeTitle: "Purpose",
    lines: [
      "A meeting, a lecture, a video in a language you are still learning.",
      "Words you would rather read than play back.",
      "Sound that has no reason to leave the room.",
    ],
    aim: "Voiced writes down whatever your Mac can hear, while it is being said, and sends it nowhere. Keep the transcript, play back any sentence, or speak into an iPhone and have it typed on the Mac.",
    sides: [
      ["On the Mac", "Pick an input, press the microphone and read along. Every sentence is saved, with its audio, in a folder of your own."],
      ["From the iPhone", "The iPhone app transcribes on the phone. Hold the microphone, and what you say is typed at the Mac's cursor or handed to Claude Code."],
    ],
    featuresTitle: "Features",
    features: [
      ["Sentence by sentence, as it is said", "The sentence still being spoken shows live. Once it ends it gets its own row and timestamp. Click a row to copy it, or to play its audio from that moment on."],
      ["Any input the Mac has", "A microphone, or a Loopback or BlackHole virtual device carrying the sound of another app: a call, a video, a stream."],
      ["Whisper, running on the Mac", "Four WhisperKit models: Large v3 Turbo, Large v3, and two tuned for Chinese and for Japanese. Each is downloaded once and cached. Ten recognition languages, or auto detect."],
      ["A translation under each sentence", "Turn on translation and every sentence carries its translation in smaller grey type beneath it. macOS's own Translation framework does it, also on the Mac."],
      ["Speak on the iPhone, type on the Mac", "Hold the microphone in Voiced on an iPhone and the sentence is pasted wherever the Mac's cursor is, such as a terminal prompt. Or have Claude Code carry it out in a folder you choose."],
      ["The speech, not the room", "Set an energy threshold, measure the background noise and subtract it, and turn on the voice filter so music and hum stop holding sentences open."],
      ["A history that keeps the sound", "Every record keeps its transcript and its audio. Open one to read it again, add to it, or play it from any sentence. With an OpenAI key, ask for a summary."],
    ],
    howTitle: "How to use",
    how: [
      {
        title: "Build and start",
        steps: [
          "On a Mac with macOS 14 or later, clone the repository. Apple Silicon is recommended.",
          "Run ./setup.sh to install what the build needs.",
          "Run ./macos/Scripts/build-app.sh, then open macos/.build/Voiced.app.",
          "Allow microphone access when asked. Virtual audio devices need it too.",
        ],
      },
      {
        title: "Transcribe what you hear",
        steps: [
          "Pick an input in the sidebar.",
          "Pin the language you speak most, or leave it on auto detect if it keeps changing.",
          "Click the microphone to start, and the stop button to finish.",
          "Click a row to copy it. The transcript is saved as you go.",
        ],
      },
      {
        title: "Caption another app",
        steps: [
          "In Loopback, make a virtual device with the app as its source. Or install BlackHole and, in Audio MIDI Setup, make a Multi-Output Device that sends to both your speakers and BlackHole.",
          "Choose that device under Input in Voiced.",
          "Play the call or the video, and start recognition.",
          "If quiet passages are missed, lower the energy threshold. Recognition preview helps to tune it.",
        ],
      },
      {
        title: "Type on the Mac from an iPhone",
        steps: [
          "Build the iPhone app from the ios folder in Xcode and run it on your phone.",
          "On the Mac, run ./install.sh, then voiced service start, and allow voiced under Accessibility.",
          "On the iPhone, turn on Send to Machine in General settings and pick Type, Type and Return, or Run.",
          "On the same Wi-Fi, hold the microphone and speak. When you let go, the sentence is typed at the Mac's cursor.",
        ],
      },
    ],
    phoneLink: "Voiced for iPhone",
    serviceLink: "voiced service",
    shotAlt: "Voiced on a Mac and on an iPhone",
  },
  zh: {
    title: "Voiced — 在 Mac 本机运行的实时语音识别",
    tagline: "话一出口就变成文字，全在你自己的 Mac 上。",
    lede: "Voiced 是一款原生 macOS 应用，监听麦克风或任何音频输入，把听到的内容逐句记下来，并附上时间戳。识别用 Whisper 模型在 Mac 上完成，音频和文字都不会离开这台电脑。",
    open: "在 GitHub 上获取 Voiced",
    purposeTitle: "目的",
    lines: [
      "一场会议，一节课，一段还没完全听懂的外语视频。",
      "宁愿读一遍，也不想再听一遍的话。",
      "没有理由传出这个房间的声音。",
    ],
    aim: "Voiced 把 Mac 能听到的一切在说出的同时记下来，而且不发往任何地方。保存文字记录，回放任意一句，或者对着 iPhone 说话，让文字打在 Mac 上。",
    sides: [
      ["在 Mac 上", "选好输入，按下麦克风，边听边读。每一句都连同音频保存在你自己的文件夹里。"],
      ["从 iPhone", "iPhone 应用在手机上识别。按住麦克风说话，内容会打在 Mac 的光标处，或者交给 Claude Code 去执行。"],
    ],
    featuresTitle: "功能",
    features: [
      ["逐句出字，边说边记", "正在说的那一句实时显示，说完后单独成行并带上时间戳。点一下某一行可以复制，也可以从那一刻开始播放音频。"],
      ["Mac 上的任何输入", "麦克风，或者承载其他应用声音的 Loopback、BlackHole 虚拟设备：通话、视频、直播都可以。"],
      ["Whisper 在 Mac 上运行", "四个 WhisperKit 模型：Large v3 Turbo、Large v3，以及分别为中文和日语调优的两个。每个只下载一次并缓存。支持十种识别语言，也可以自动检测。"],
      ["每句下面附上译文", "打开翻译后，每一句下方都会用较小的灰色字显示译文。翻译由 macOS 自带的 Translation 框架完成，同样在本机。"],
      ["在 iPhone 上说，在 Mac 上打字", "在 iPhone 的 Voiced 里按住麦克风说话，这句话会粘贴到 Mac 光标所在的位置，比如终端的提示符。也可以让 Claude Code 在你指定的文件夹里执行。"],
      ["只听说话，不听房间", "设定能量阈值，测量背景噪音并减掉它，再打开人声过滤，音乐和嗡嗡声就不会再让句子迟迟结束不了。"],
      ["连声音一起保存的历史", "每条记录都保存文字和音频。打开一条可以重新阅读、继续追加，或从任意一句开始播放。填入 OpenAI 密钥后还能生成摘要。"],
    ],
    howTitle: "使用方法",
    how: [
      {
        title: "构建并启动",
        steps: [
          "在 macOS 14 或更高版本的 Mac 上克隆仓库，推荐 Apple Silicon。",
          "运行 ./setup.sh，安装构建所需的工具。",
          "运行 ./macos/Scripts/build-app.sh，然后打开 macos/.build/Voiced.app。",
          "按提示允许麦克风权限。虚拟音频设备同样需要这个权限。",
        ],
      },
      {
        title: "把听到的转成文字",
        steps: [
          "在侧边栏选择输入。",
          "固定为最常说的语言；如果语言经常切换，就保留自动检测。",
          "点麦克风开始，点停止按钮结束。",
          "点一行即可复制。文字记录会边录边保存。",
        ],
      },
      {
        title: "给其他应用加字幕",
        steps: [
          "在 Loopback 里新建一个虚拟设备，把目标应用设为来源。或者安装 BlackHole，在“音频 MIDI 设置”里建一个同时输出到扬声器和 BlackHole 的多输出设备。",
          "在 Voiced 的“输入”里选择这个设备。",
          "播放通话或视频，开始识别。",
          "如果小声的部分没被识别，就调低能量阈值，可以用“识别预览”来调。",
        ],
      },
      {
        title: "用 iPhone 在 Mac 上打字",
        steps: [
          "用 Xcode 从 ios 文件夹构建 iPhone 应用，装到手机上。",
          "在 Mac 上运行 ./install.sh，再运行 voiced service start，并在“辅助功能”里允许 voiced。",
          "在 iPhone 的“通用”设置里打开“发送到电脑”，选择打字、打字并回车，或运行。",
          "在同一个 Wi-Fi 下按住麦克风说话，松开后这句话就会打在 Mac 的光标处。",
        ],
      },
    ],
    phoneLink: "Voiced iPhone 版",
    serviceLink: "voiced 服务",
    shotAlt: "Mac 和 iPhone 上的 Voiced",
  },
  ja: {
    title: "Voiced — Mac の中で動くリアルタイム音声認識",
    tagline: "話したそばから文字になる。すべて自分の Mac の中で。",
    lede: "Voiced は、マイクやあらゆるオーディオ入力を聞き取り、聞こえた内容を一文ずつタイムスタンプ付きで書き起こすネイティブ macOS アプリです。認識は Whisper モデルで Mac 上で行われ、音声も文字起こしも Mac の外に出ません。",
    open: "GitHub で Voiced を入手",
    purposeTitle: "目的",
    lines: [
      "会議、講義、まだ聞き取りきれない外国語の動画。",
      "聞き直すより、読み返したい言葉。",
      "部屋の外に出す理由のない音。",
    ],
    aim: "Voiced は、Mac に聞こえるものを話されている間に書き起こし、どこにも送りません。文字起こしを残し、どの文でも再生でき、iPhone に話しかければ Mac に入力されます。",
    sides: [
      ["Mac で", "入力を選んでマイクを押せば、あとは読むだけ。すべての文は音声と一緒に自分のフォルダに保存されます。"],
      ["iPhone から", "iPhone アプリは端末上で認識します。マイクを押したまま話すと、Mac のカーソル位置に入力されるか、Claude Code に渡されます。"],
    ],
    featuresTitle: "機能",
    features: [
      ["一文ずつ、話されたそばから", "話している途中の文はライブで表示され、終わると自分の行とタイムスタンプが付きます。行をクリックするとコピー、またはその時点から音声を再生できます。"],
      ["Mac のどんな入力でも", "マイクのほか、別のアプリの音を流す Loopback や BlackHole の仮想デバイスにも対応。通話、動画、配信も書き起こせます。"],
      ["Whisper が Mac の中で動く", "WhisperKit のモデルを四つ用意：Large v3 Turbo、Large v3、そして中国語向けと日本語向けにチューニングされた二つ。一度ダウンロードすればキャッシュされます。認識言語は十種類、自動判別も可能。"],
      ["各文の下に翻訳を", "翻訳をオンにすると、各文の下に小さなグレーの文字で訳文が表示されます。翻訳は macOS 標準の Translation フレームワークで、これも Mac の中で行われます。"],
      ["iPhone で話し、Mac で入力", "iPhone の Voiced でマイクを押したまま話すと、その文が Mac のカーソル位置、たとえばターミナルのプロンプトに貼り付けられます。指定したフォルダで Claude Code に実行させることもできます。"],
      ["部屋ではなく、声だけを", "エネルギーしきい値を設定し、背景ノイズを測って差し引き、音声フィルターをオンにすれば、音楽やハム音で文がいつまでも終わらないことはなくなります。"],
      ["音ごと残る履歴", "記録ごとに文字起こしと音声を保存します。開いて読み返す、続きを追記する、どの文からでも再生する。OpenAI キーを入れれば要約も作れます。"],
    ],
    howTitle: "使い方",
    how: [
      {
        title: "ビルドして起動する",
        steps: [
          "macOS 14 以降の Mac でリポジトリをクローンします。Apple Silicon を推奨します。",
          "./setup.sh を実行して、ビルドに必要なものをインストールします。",
          "./macos/Scripts/build-app.sh を実行し、macos/.build/Voiced.app を開きます。",
          "求められたらマイクへのアクセスを許可します。仮想オーディオデバイスにも必要です。",
        ],
      },
      {
        title: "聞こえたものを書き起こす",
        steps: [
          "サイドバーで入力を選びます。",
          "よく話す言語に固定します。言語がよく切り替わるなら自動判別のままにします。",
          "マイクをクリックして開始し、停止ボタンで終了します。",
          "行をクリックするとコピーできます。文字起こしは随時保存されます。",
        ],
      },
      {
        title: "別のアプリに字幕を付ける",
        steps: [
          "Loopback で、対象のアプリをソースにした仮想デバイスを作ります。または BlackHole をインストールし、「Audio MIDI 設定」でスピーカーと BlackHole の両方に出力する複数出力装置を作ります。",
          "Voiced の「入力」でそのデバイスを選びます。",
          "通話や動画を再生して、認識を開始します。",
          "小さな声が拾われないときは、エネルギーしきい値を下げます。「認識プレビュー」で調整できます。",
        ],
      },
      {
        title: "iPhone から Mac に入力する",
        steps: [
          "Xcode で ios フォルダから iPhone アプリをビルドし、iPhone で実行します。",
          "Mac で ./install.sh を実行し、voiced service start で起動して、「アクセシビリティ」で voiced を許可します。",
          "iPhone の「一般」設定で「マシンに送信」をオンにし、入力、入力して改行、実行のどれかを選びます。",
          "同じ Wi-Fi でマイクを押したまま話します。指を離すと、その文が Mac のカーソル位置に入力されます。",
        ],
      },
    ],
    phoneLink: "Voiced for iPhone",
    serviceLink: "voiced サービス",
    shotAlt: "Mac と iPhone の Voiced",
  },
  fr: {
    title: "Voiced — reconnaissance vocale locale et en temps réel pour macOS",
    tagline: "Ce qui se dit devient texte au moment où on le dit, sur votre propre Mac.",
    lede: "Voiced est une app macOS native qui écoute un micro ou n'importe quelle autre entrée audio et note ce qu'elle entend, phrase par phrase, horodatée. La reconnaissance tourne sur le Mac avec les modèles Whisper : l'audio et la transcription n'en sortent jamais.",
    open: "Obtenir Voiced sur GitHub",
    purposeTitle: "À quoi ça sert",
    lines: [
      "Une réunion, un cours, une vidéo dans une langue que vous apprenez encore.",
      "Des mots que vous préférez lire plutôt que réécouter.",
      "Un son qui n'a aucune raison de quitter la pièce.",
    ],
    aim: "Voiced note tout ce que votre Mac entend, pendant que c'est dit, et ne l'envoie nulle part. Gardez la transcription, réécoutez n'importe quelle phrase, ou parlez à un iPhone pour que le texte soit tapé sur le Mac.",
    sides: [
      ["Sur le Mac", "Choisissez une entrée, appuyez sur le micro et lisez au fil de l'eau. Chaque phrase est enregistrée, avec son audio, dans un dossier à vous."],
      ["Depuis l'iPhone", "L'app iPhone transcrit sur le téléphone. Maintenez le micro, et ce que vous dites est tapé au curseur du Mac ou confié à Claude Code."],
    ],
    featuresTitle: "Fonctionnalités",
    features: [
      ["Phrase par phrase, au fil de la parole", "La phrase en cours s'affiche en direct. Une fois terminée, elle obtient sa propre ligne et son horodatage. Cliquez sur une ligne pour la copier, ou pour lire son audio à partir de ce moment."],
      ["Toutes les entrées du Mac", "Un micro, ou un périphérique virtuel Loopback ou BlackHole qui transporte le son d'une autre app : un appel, une vidéo, un direct."],
      ["Whisper, sur le Mac", "Quatre modèles WhisperKit : Large v3 Turbo, Large v3, et deux affinés pour le chinois et pour le japonais. Chacun est téléchargé une fois puis mis en cache. Dix langues de reconnaissance, ou la détection automatique."],
      ["Une traduction sous chaque phrase", "Activez la traduction et chaque phrase porte sa traduction en petits caractères gris juste en dessous. C'est le framework Translation de macOS qui s'en charge, lui aussi sur le Mac."],
      ["Parlez sur l'iPhone, tapez sur le Mac", "Maintenez le micro dans Voiced sur un iPhone et la phrase est collée là où se trouve le curseur du Mac, par exemple une invite de terminal. Ou laissez Claude Code l'exécuter dans le dossier de votre choix."],
      ["La voix, pas la pièce", "Réglez un seuil d'énergie, mesurez le bruit de fond pour le soustraire, et activez le filtre vocal pour que la musique et les bourdonnements ne gardent plus les phrases ouvertes."],
      ["Un historique qui garde le son", "Chaque enregistrement conserve sa transcription et son audio. Ouvrez-en un pour le relire, le compléter ou le réécouter à partir de n'importe quelle phrase. Avec une clé OpenAI, demandez un résumé."],
    ],
    howTitle: "Mode d'emploi",
    how: [
      {
        title: "Compiler et lancer",
        steps: [
          "Sur un Mac sous macOS 14 ou plus récent, clonez le dépôt. Apple Silicon est recommandé.",
          "Lancez ./setup.sh pour installer ce dont la compilation a besoin.",
          "Lancez ./macos/Scripts/build-app.sh, puis ouvrez macos/.build/Voiced.app.",
          "Autorisez l'accès au micro quand c'est demandé. Les périphériques audio virtuels en ont besoin aussi.",
        ],
      },
      {
        title: "Transcrire ce que vous entendez",
        steps: [
          "Choisissez une entrée dans la barre latérale.",
          "Fixez la langue que vous parlez le plus, ou laissez la détection automatique si elle change souvent.",
          "Cliquez sur le micro pour commencer, et sur le bouton d'arrêt pour finir.",
          "Cliquez sur une ligne pour la copier. La transcription est enregistrée au fur et à mesure.",
        ],
      },
      {
        title: "Sous-titrer une autre app",
        steps: [
          "Dans Loopback, créez un périphérique virtuel avec l'app comme source. Ou installez BlackHole et, dans Configuration audio et MIDI, créez un périphérique à sortie multiple qui envoie à la fois vers vos haut-parleurs et vers BlackHole.",
          "Choisissez ce périphérique sous « Entrée » dans Voiced.",
          "Lancez l'appel ou la vidéo, et démarrez la reconnaissance.",
          "Si les passages calmes sont manqués, baissez le seuil d'énergie. L'« Aperçu de la reconnaissance » aide à le régler.",
        ],
      },
      {
        title: "Taper sur le Mac depuis un iPhone",
        steps: [
          "Compilez l'app iPhone depuis le dossier ios dans Xcode et lancez-la sur votre téléphone.",
          "Sur le Mac, lancez ./install.sh, puis voiced service start, et autorisez voiced dans « Accessibilité ».",
          "Sur l'iPhone, activez « Envoyer à la machine » dans les réglages « Général » et choisissez Taper, Taper et Retour, ou Exécuter.",
          "Sur le même Wi-Fi, maintenez le micro et parlez. Quand vous relâchez, la phrase est tapée au curseur du Mac.",
        ],
      },
    ],
    phoneLink: "Voiced pour iPhone",
    serviceLink: "Service voiced",
    shotAlt: "Voiced sur un Mac et sur un iPhone",
  },
  es: {
    title: "Voiced — reconocimiento de voz local y en tiempo real para macOS",
    tagline: "Lo que se dice se convierte en texto mientras se dice, en tu propio Mac.",
    lede: "Voiced es una app nativa de macOS que escucha un micrófono o cualquier otra entrada de audio y anota lo que oye, frase a frase, con marcas de tiempo. El reconocimiento se ejecuta en el Mac con modelos Whisper, así que ni el audio ni la transcripción salen de él.",
    open: "Consigue Voiced en GitHub",
    purposeTitle: "Para qué sirve",
    lines: [
      "Una reunión, una clase, un vídeo en un idioma que aún estás aprendiendo.",
      "Palabras que prefieres leer antes que volver a escuchar.",
      "Sonido que no tiene por qué salir de la habitación.",
    ],
    aim: "Voiced anota todo lo que tu Mac puede oír, mientras se dice, y no lo envía a ninguna parte. Guarda la transcripción, vuelve a escuchar cualquier frase, o habla a un iPhone y que se escriba en el Mac.",
    sides: [
      ["En el Mac", "Elige una entrada, pulsa el micrófono y ve leyendo. Cada frase se guarda, con su audio, en una carpeta tuya."],
      ["Desde el iPhone", "La app de iPhone transcribe en el propio teléfono. Mantén pulsado el micrófono y lo que digas se escribe en el cursor del Mac o se le pasa a Claude Code."],
    ],
    featuresTitle: "Funciones",
    features: [
      ["Frase a frase, mientras se habla", "La frase que aún se está diciendo aparece en directo. Al terminar, recibe su propia fila y su marca de tiempo. Haz clic en una fila para copiarla, o para reproducir su audio desde ese momento."],
      ["Cualquier entrada del Mac", "Un micrófono, o un dispositivo virtual de Loopback o BlackHole que lleve el sonido de otra app: una llamada, un vídeo, una retransmisión."],
      ["Whisper, en el Mac", "Cuatro modelos de WhisperKit: Large v3 Turbo, Large v3 y dos ajustados para chino y para japonés. Cada uno se descarga una vez y queda en caché. Diez idiomas de reconocimiento, o detección automática."],
      ["Una traducción bajo cada frase", "Activa la traducción y cada frase lleva su traducción debajo, en letra gris más pequeña. Lo hace el framework Translation del propio macOS, también en el Mac."],
      ["Habla en el iPhone, escribe en el Mac", "Mantén pulsado el micrófono en Voiced en un iPhone y la frase se pega donde esté el cursor del Mac, como el prompt de un terminal. O deja que Claude Code la ejecute en la carpeta que elijas."],
      ["La voz, no la habitación", "Fija un umbral de energía, mide el ruido de fondo para restarlo y activa el filtro de voz para que la música y el zumbido dejen de mantener las frases abiertas."],
      ["Un historial que conserva el sonido", "Cada grabación guarda su transcripción y su audio. Abre una para releerla, ampliarla o reproducirla desde cualquier frase. Con una clave de OpenAI, pide un resumen."],
    ],
    howTitle: "Cómo se usa",
    how: [
      {
        title: "Compilar y arrancar",
        steps: [
          "En un Mac con macOS 14 o posterior, clona el repositorio. Se recomienda Apple Silicon.",
          "Ejecuta ./setup.sh para instalar lo que necesita la compilación.",
          "Ejecuta ./macos/Scripts/build-app.sh y luego abre macos/.build/Voiced.app.",
          "Permite el acceso al micrófono cuando se te pida. Los dispositivos de audio virtuales también lo necesitan.",
        ],
      },
      {
        title: "Transcribir lo que oyes",
        steps: [
          "Elige una entrada en la barra lateral.",
          "Fija el idioma que más hablas, o deja la detección automática si va cambiando.",
          "Haz clic en el micrófono para empezar y en el botón de parar para terminar.",
          "Haz clic en una fila para copiarla. La transcripción se guarda sobre la marcha.",
        ],
      },
      {
        title: "Subtitular otra app",
        steps: [
          "En Loopback, crea un dispositivo virtual con la app como fuente. O instala BlackHole y, en Configuración de Audio MIDI, crea un dispositivo de salida múltiple que envíe a tus altavoces y a BlackHole a la vez.",
          "Elige ese dispositivo en «Entrada» en Voiced.",
          "Reproduce la llamada o el vídeo e inicia el reconocimiento.",
          "Si se pierden los pasajes tranquilos, baja el umbral de energía. La «Vista previa del reconocimiento» ayuda a ajustarlo.",
        ],
      },
      {
        title: "Escribir en el Mac desde un iPhone",
        steps: [
          "Compila la app de iPhone desde la carpeta ios en Xcode y ejecútala en tu teléfono.",
          "En el Mac, ejecuta ./install.sh, luego voiced service start, y permite voiced en «Accesibilidad».",
          "En el iPhone, activa «Enviar a la máquina» en los ajustes «General» y elige Escribir, Escribir y Retorno, o Ejecutar.",
          "En la misma Wi-Fi, mantén pulsado el micrófono y habla. Al soltar, la frase se escribe en el cursor del Mac.",
        ],
      },
    ],
    phoneLink: "Voiced para iPhone",
    serviceLink: "Servicio voiced",
    shotAlt: "Voiced en un Mac y en un iPhone",
  },
  de: {
    title: "Voiced — lokale Spracherkennung in Echtzeit für macOS",
    tagline: "Was gesagt wird, wird zu Text, während es gesagt wird, auf deinem eigenen Mac.",
    lede: "Voiced ist eine native macOS-App, die einem Mikrofon oder jedem anderen Audioeingang zuhört und aufschreibt, was sie hört, Satz für Satz, mit Zeitstempeln. Die Erkennung läuft mit Whisper-Modellen auf dem Mac, Audio und Transkript verlassen ihn also nie.",
    open: "Voiced auf GitHub holen",
    purposeTitle: "Wofür",
    lines: [
      "Ein Meeting, eine Vorlesung, ein Video in einer Sprache, die du noch lernst.",
      "Worte, die du lieber liest, als sie noch einmal abzuspielen.",
      "Ton, der keinen Grund hat, den Raum zu verlassen.",
    ],
    aim: "Voiced schreibt auf, was dein Mac hören kann, während es gesagt wird, und schickt es nirgendwohin. Behalte das Transkript, spiel jeden Satz erneut ab, oder sprich in ein iPhone und lass es auf dem Mac tippen.",
    sides: [
      ["Auf dem Mac", "Eingang wählen, aufs Mikrofon drücken und mitlesen. Jeder Satz wird mit seinem Audio in einem eigenen Ordner gespeichert."],
      ["Vom iPhone aus", "Die iPhone-App transkribiert auf dem Telefon. Halte das Mikrofon gedrückt, und was du sagst, wird am Cursor des Macs getippt oder an Claude Code übergeben."],
    ],
    featuresTitle: "Funktionen",
    features: [
      ["Satz für Satz, während gesprochen wird", "Der Satz, der gerade gesprochen wird, erscheint live. Sobald er endet, bekommt er eine eigene Zeile und einen Zeitstempel. Klick auf eine Zeile, um sie zu kopieren oder ihr Audio ab diesem Moment abzuspielen."],
      ["Jeder Eingang, den der Mac hat", "Ein Mikrofon, oder ein virtuelles Loopback- oder BlackHole-Gerät mit dem Ton einer anderen App: ein Anruf, ein Video, ein Stream."],
      ["Whisper, auf dem Mac", "Vier WhisperKit-Modelle: Large v3 Turbo, Large v3 und zwei, die auf Chinesisch und auf Japanisch abgestimmt sind. Jedes wird einmal geladen und zwischengespeichert. Zehn Erkennungssprachen, oder automatische Erkennung."],
      ["Eine Übersetzung unter jedem Satz", "Schalte die Übersetzung ein, und unter jedem Satz steht seine Übersetzung in kleinerer grauer Schrift. Das erledigt das Translation-Framework von macOS, ebenfalls auf dem Mac."],
      ["Auf dem iPhone sprechen, auf dem Mac tippen", "Halte in Voiced auf einem iPhone das Mikrofon gedrückt, und der Satz wird dort eingefügt, wo der Cursor des Macs steht, etwa an einem Terminal-Prompt. Oder lass Claude Code ihn in einem Ordner deiner Wahl ausführen."],
      ["Die Stimme, nicht der Raum", "Setze eine Energieschwelle, miss das Hintergrundrauschen und zieh es ab, und schalte den Stimmfilter ein, damit Musik und Brummen Sätze nicht mehr offen halten."],
      ["Ein Verlauf, der den Ton behält", "Jede Aufnahme behält ihr Transkript und ihr Audio. Öffne eine, um sie nachzulesen, zu ergänzen oder ab einem beliebigen Satz abzuspielen. Mit einem OpenAI-Schlüssel gibt es auch eine Zusammenfassung."],
    ],
    howTitle: "So geht's",
    how: [
      {
        title: "Bauen und starten",
        steps: [
          "Klone das Repository auf einem Mac mit macOS 14 oder neuer. Apple Silicon wird empfohlen.",
          "Führe ./setup.sh aus, um zu installieren, was der Build braucht.",
          "Führe ./macos/Scripts/build-app.sh aus und öffne dann macos/.build/Voiced.app.",
          "Erlaube den Mikrofonzugriff, wenn danach gefragt wird. Virtuelle Audiogeräte brauchen ihn auch.",
        ],
      },
      {
        title: "Transkribieren, was du hörst",
        steps: [
          "Wähle in der Seitenleiste einen Eingang.",
          "Leg die Sprache fest, die du am meisten sprichst, oder lass die automatische Erkennung an, wenn sie oft wechselt.",
          "Klick aufs Mikrofon, um zu starten, und auf die Stopptaste, um zu beenden.",
          "Klick auf eine Zeile, um sie zu kopieren. Das Transkript wird laufend gespeichert.",
        ],
      },
      {
        title: "Eine andere App untertiteln",
        steps: [
          "Erstelle in Loopback ein virtuelles Gerät mit der App als Quelle. Oder installiere BlackHole und erstelle in Audio-MIDI-Setup ein Gerät mit mehreren Ausgängen, das gleichzeitig an deine Lautsprecher und an BlackHole sendet.",
          "Wähle dieses Gerät in Voiced unter „Eingang“.",
          "Spiel den Anruf oder das Video ab und starte die Erkennung.",
          "Wenn leise Passagen fehlen, senke die Energieschwelle. Die „Erkennungsvorschau“ hilft beim Einstellen.",
        ],
      },
      {
        title: "Vom iPhone auf dem Mac tippen",
        steps: [
          "Baue die iPhone-App aus dem Ordner ios in Xcode und führe sie auf deinem Telefon aus.",
          "Führe auf dem Mac ./install.sh aus, dann voiced service start, und erlaube voiced unter „Bedienungshilfen“.",
          "Schalte auf dem iPhone in den Einstellungen unter „Allgemein“ „An Rechner senden“ ein und wähle Tippen, Tippen und Return oder Ausführen.",
          "Halte im selben WLAN das Mikrofon gedrückt und sprich. Wenn du loslässt, wird der Satz am Cursor des Macs getippt.",
        ],
      },
    ],
    phoneLink: "Voiced für iPhone",
    serviceLink: "voiced-Dienst",
    shotAlt: "Voiced auf einem Mac und einem iPhone",
  },
};
const LANGUAGES = [
  { code: "en", label: "EN" },
  { code: "zh", label: "ZH" },
  { code: "ja", label: "JP" },
  { code: "fr", label: "FR" },
  { code: "es", label: "ES" },
  { code: "de", label: "DE" },
];

const STORAGE_KEY = "gcc3-lang";

// Remembered choice first, then what the browser asks for, then English.
const initialLanguage = () => {
  try {
    const saved = window.localStorage.getItem(STORAGE_KEY);
    if (saved && STRINGS[saved]) return saved;
  } catch {
    // storage can be unavailable; fall through to the browser's language
  }
  const browser = (navigator.language || "").toLowerCase();
  if (browser.startsWith("zh")) return "zh";
  if (browser.startsWith("ja")) return "ja";
  if (browser.startsWith("fr")) return "fr";
  if (browser.startsWith("es")) return "es";
  if (browser.startsWith("de")) return "de";
  return "en";
};

const useStrings = () => {
  const [language, setLanguage] = useState(initialLanguage);

  useEffect(() => {
    document.documentElement.lang = language;
  }, [language]);

  const choose = (next) => {
    try {
      window.localStorage.setItem(STORAGE_KEY, next);
    } catch {
      // not being able to remember it is not a reason to refuse the change
    }
    setLanguage(next);
  };

  return { t: STRINGS[language], language, languages: LANGUAGES, setLanguage: choose };
};

export { useStrings };
