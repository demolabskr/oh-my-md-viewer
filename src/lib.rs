//! OMMV (oh-my-md-viewer) — NSH 로 만든 Windows 전용 Markdown 뷰어.

#![cfg(windows)]

mod app;
mod copybtn;
pub mod doc;
pub mod prefs;
mod tex;
mod web;
pub mod win;

use std::{path::PathBuf, sync::OnceLock};

pub use app::App;

use nsh_core::prelude::*;

/// `nsh package` 가 앱의 UI 모음으로 찾는 곳 (루트 컴포넌트를 등록한다).
#[native_module("ommv/native")]
fn native(registry: &mut Registry) {
    registry.register::<App>();
}

pub const APP_NAME: &str = "OMMV";
pub const APP_ID: &str = "com.github.demolabskr.ommv";

static LAUNCH_FILE: OnceLock<Option<PathBuf>> = OnceLock::new();

/// 실행 인자에서 처음 열 Markdown 파일을 고른다 (`ommv.exe 문서.md`).
fn pick_launch_file(args: impl Iterator<Item = PathBuf>) -> Option<PathBuf> {
    args.filter(|a| !a.to_string_lossy().starts_with('-'))
        .map(|a| doc::absolute(&a))
        .find(|p| doc::is_markdown(p) && p.is_file())
}

/// 처음 열 파일. `nsh package` 가 만든 실행 파일은 `main.rs` 를 거치지 않으므로,
/// 처음 물을 때 직접 실행 인자(`std::env::args`)를 읽는다.
pub(crate) fn launch_file() -> Option<PathBuf> {
    LAUNCH_FILE
        .get_or_init(|| pick_launch_file(std::env::args_os().skip(1).map(PathBuf::from)))
        .clone()
}

const THEME_JSON: &str = include_str!("../assets/theme.json");

/// 앱 색상 테마 (GitHub 계열 라이트/다크).
pub fn theme_tokens() -> nsh_core::element::Tokens {
    nsh_base::tokens_of(Some(THEME_JSON)).expect("theme.json is valid")
}
