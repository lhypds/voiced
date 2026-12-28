import React, { useEffect } from "react";
import meta from "./meta.json";
import { useStrings } from "./strings";
import LanguageSwitcher from "./LanguageSwitcher";
import { FIGURES } from "./Figures";
import styles from "./voiced.module.css";
import HERO_SHOT from "./assets/mac-and-iphone.webp";
import AUDIO_INPUT_SHOT from "./assets/audio-input.webp";
import TRANSLATION_SHOT from "./assets/translation.webp";
import SEND_SHOT from "./assets/send-to-machine.webp";
import HISTORY_SHOT from "./assets/history.webp";
import RUN_SHOT from "./assets/run-result.webp";

// Voiced is built from source, so the one button leads to the repository.
const { github } = meta.repositories[0];

// Screenshots of the Mac app, by feature (the order of t.features). A
// feature without one keeps its drawing from Figures.jsx.
const SHOTS = {
  0: HERO_SHOT,
  1: AUDIO_INPUT_SHOT,
  2: RUN_SHOT,
  3: TRANSLATION_SHOT,
  4: SEND_SHOT,
  6: HISTORY_SHOT,
};

export default function Voiced() {
  const { t, language, languages, setLanguage } = useStrings();
  useEffect(() => {
    document.title = t.title;
  }, [t]);

  return (
    <main className={styles.page}>
      <nav className={styles.topbar}>
        <a className={styles.home} href="/">gcc³</a>
        <span className={styles.crumb}>/</span>
        <a className={styles.home} href="/apps">apps</a>
        <span className={styles.crumb}>/</span>
        <span className={styles.crumb}>voiced</span>
        <LanguageSwitcher language={language} languages={languages} onChange={setLanguage} />
      </nav>
      <header className={styles.hero}>
        <div>
          <h1 className={styles.wordmark}>Voiced</h1>
          <h2 className={styles.tagline}>{t.tagline}</h2>
          <p className={styles.lede}>{t.lede}</p>
        </div>
        <a className={styles.primary} href={github}>{t.open}</a>
      </header>

      <figure className={styles.heroShot}>
        <img src={HERO_SHOT} alt={t.shotAlt} />
      </figure>

      <section className={styles.part}>
        <h2 className={styles.partTitle}>{t.purposeTitle}</h2>
        <div className={styles.lines}>
          {t.lines.map((line) => <p key={line}>{line}</p>)}
        </div>
        <p className={styles.aim}>{t.aim}</p>
        <div className={styles.grid}>
          {t.sides.map(([name, body]) => (
            <div className={styles.tile} key={name}>
              <h3 className={styles.sideName}>{name}</h3>
              <p>{body}</p>
            </div>
          ))}
        </div>
      </section>

      {/* One tile per feature, each with its picture. The first runs the full
          width; the rest stand two to a row. */}
      <section className={styles.part}>
        <h2 className={styles.partTitle}>{t.featuresTitle}</h2>
        <div className={styles.grid}>
          {t.features.map(([name, body], i) => (
            <div className={i === 0 ? styles.tileWide : styles.tile} key={name}>
              <h3>{name}</h3>
              <p>{body}</p>
              {SHOTS[i] ? (
                <figure className={styles.shotFigure}>
                  <img src={SHOTS[i]} alt={i === 0 ? t.shotAlt : name} loading={i === 0 ? undefined : "lazy"} />
                </figure>
              ) : (
                <figure className={styles.figure}>{FIGURES[i]}</figure>
              )}
            </div>
          ))}
        </div>
      </section>

      <section className={styles.part}>
        <h2 className={styles.partTitle}>{t.howTitle}</h2>
        <div className={styles.grid}>
          {t.how.map((way) => (
            <div className={styles.how} key={way.title}>
              <h3>{way.title}</h3>
              <ol className={styles.steps}>
                {way.steps.map((step) => <li key={step}>{step}</li>)}
              </ol>
            </div>
          ))}
        </div>
        <div className={styles.closing}>
          <a className={styles.primary} href={github}>{t.open}</a>
        </div>
      </section>

      <footer className={styles.footer}>
        <div className={styles.footerLinks}>
          <a href={github} target="_blank" rel="noopener">GitHub</a>
          <a href={github + "/tree/HEAD/ios"} target="_blank" rel="noopener">{t.phoneLink}</a>
          <a href={github + "/tree/HEAD/service"} target="_blank" rel="noopener">{t.serviceLink}</a>
          <a href="/">gcc³</a>
        </div>
        <div>© 2026 gcc3.com</div>
      </footer>
    </main>
  );
}
