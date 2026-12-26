//! Shows the Claude Code runs of Run-mode sentences in a terminal window this service opens. The
//! runner runs Claude Code itself; the window only follows each run's events
//! (`voiced --claude-follow`, see transcript.rs), as ~/code/tm's run windows do.
//!
//! The first run opens a window in its folder; a later one is followed in the same window once the
//! one before is over. Once the last is over the window counts down three seconds and closes by
//! itself; the next run opens a new one. A run in another folder opens a new window too.
//!
//! macOS drives Terminal, or iTerm2 when the `terminal` setting says so, through AppleScript
//! (mac.rs); Windows gives each window its own console, which is the follow process's (windows.rs).

#[cfg(target_os = "macos")]
mod mac;
#[cfg(target_os = "macos")]
pub use mac::Terminal;

#[cfg(windows)]
mod windows;
#[cfg(windows)]
pub use self::windows::Terminal;

#[cfg(not(any(target_os = "macos", windows)))]
mod none {
    use std::path::Path;
    #[derive(Default)]
    pub struct Terminal;
    impl Terminal {
        pub fn follow(&mut self, _log: &Path, _sentence: &str, _folder: &str) {}
        pub fn tick(&mut self) {}
        pub fn close_for_shutdown(&mut self) {}
    }
}
#[cfg(not(any(target_os = "macos", windows)))]
pub use none::Terminal;

/// The permission modes, as the Configurations window lists them and as the setting names them.
pub const PERMISSION_MODES: [&str; 6] = ["default", "acceptEdits", "auto", "plan", "dontAsk", "bypassPermissions"];

/// A setting of the service: the environment variable `variable`, or on macOS, when that is not
/// set, `defaults write com.local.voiced.input <key> <value>`. Empty when neither is set.
fn setting(variable: &str, key: &str) -> String {
    let value = std::env::var(variable).unwrap_or_default();
    #[cfg(target_os = "macos")]
    let value = if value.is_empty() {
        std::process::Command::new("/usr/bin/defaults")
            .args(["read", "com.local.voiced.input", key])
            .output()
            .map(|output| String::from_utf8_lossy(&output.stdout).trim().to_string())
            .unwrap_or(value)
    } else {
        value
    };
    #[cfg(not(target_os = "macos"))]
    let _ = key;
    value
}

/// What Claude may do without asking: `acceptEdits` unless set otherwise, by the environment
/// variable VOICED_PERMISSION_MODE or, on macOS, by
/// `defaults write com.local.voiced.input claudePermissionMode <mode>`, which the Configurations
/// window does. Read for every run.
pub fn permission_mode() -> String {
    let mode = setting("VOICED_PERMISSION_MODE", "claudePermissionMode");
    if PERMISSION_MODES.contains(&mode.as_str()) { mode } else { "acceptEdits".into() }
}

/// The terminal app a run's window opens in, on macOS: `Terminal` unless set otherwise, by the
/// environment variable VOICED_TERMINAL or by
/// `defaults write com.local.voiced.input terminal <app>`. Read for every new window.
#[cfg(target_os = "macos")]
pub fn terminal_app() -> String {
    setting("VOICED_TERMINAL", "terminal")
}

/// The terminal apps a run's window can open in, as the Configurations window lists them and as
/// the setting names them; the first is the default.
#[cfg(target_os = "macos")]
pub const TERMINAL_APPS: [&str; 2] = ["Terminal", "iTerm2"];

/// Which of `TERMINAL_APPS` the setting names now.
#[cfg(target_os = "macos")]
pub fn terminal_choice() -> usize {
    usize::from(terminal_app().to_lowercase().starts_with("iterm"))
}

/// Keeps a setting chosen in the Configurations window. The environment variable, when set, still
/// comes first.
#[cfg(target_os = "macos")]
fn keep_setting(key: &str, value: &str) {
    let written = std::process::Command::new("/usr/bin/defaults")
        .args(["write", "com.local.voiced.input", key, value])
        .status();
    match written {
        Ok(status) if status.success() => crate::log!("Setting {key} is now {value}"),
        _ => crate::log!("Could not keep the setting {key}"),
    }
}

/// Keeps the terminal app chosen, for the next window opened.
#[cfg(target_os = "macos")]
pub fn set_terminal_app(name: &str) {
    keep_setting("terminal", name);
}

/// Keeps the permission mode chosen, for the next run.
#[cfg(target_os = "macos")]
pub fn set_permission_mode(mode: &str) {
    keep_setting("claudePermissionMode", mode);
}

/// This binary, as the follow command runs it.
pub fn executable() -> std::path::PathBuf {
    std::env::current_exe()
        .and_then(|path| path.canonicalize())
        .unwrap_or_else(|_| std::path::PathBuf::from(std::env::args().next().unwrap_or_else(|| "voiced".into())))
}
