//! 환경설정 (`%APPDATA%\OMMV\prefs.json`).

use std::{fs, path::PathBuf};

use serde::{Deserialize, Serialize};

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Theme {
    #[default]
    System,
    Light,
    Dark,
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Width {
    Narrow,
    #[default]
    Medium,
    Wide,
    Full,
}

impl Width {
    pub const ALL: [Width; 4] = [Width::Narrow, Width::Medium, Width::Wide, Width::Full];

    pub fn label(self) -> &'static str {
        match self {
            Width::Narrow => "좁게",
            Width::Medium => "보통",
            Width::Wide => "넓게",
            Width::Full => "전체",
        }
    }

    /// 본문 최대 너비 (pt). `None` 이면 제한 없음.
    pub fn max_points(self) -> Option<f32> {
        match self {
            Width::Narrow => Some(720.0),
            Width::Medium => Some(920.0),
            Width::Wide => Some(1240.0),
            Width::Full => None,
        }
    }
}

/// 마지막 창 위치. 모두 화면 픽셀 단위.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize)]
pub struct Rect {
    pub x: i32,
    pub y: i32,
    pub width: i32,
    pub height: i32,
}

#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct Prefs {
    pub theme: Theme,
    pub toc: bool,
    pub width: Width,
    /// 확대 단계 (0.5 단위, -3 ~ 5).
    pub zoom: f32,
    /// 마지막 일반(최대화 아님) 창 크기·위치.
    pub bounds: Option<Rect>,
    /// 마지막으로 있던 모니터.
    pub display: Option<Rect>,
    pub recent: Vec<String>,
}

impl Default for Prefs {
    fn default() -> Self {
        Prefs {
            theme: Theme::System,
            toc: true,
            width: Width::Medium,
            zoom: 0.0,
            bounds: None,
            display: None,
            recent: Vec::new(),
        }
    }
}

impl Prefs {
    /// 글자 크기 배율.
    pub fn scale(&self) -> f32 {
        1.2f32.powf(self.zoom)
    }

    pub fn zoom_by(&mut self, step: f32) {
        self.zoom = (((self.zoom + step) * 2.0).round() / 2.0).clamp(-3.0, 5.0);
    }

    pub fn push_recent(&mut self, path: &str) {
        self.recent.retain(|r| !r.eq_ignore_ascii_case(path));
        self.recent.insert(0, path.to_owned());
        self.recent.truncate(10);
    }
}

fn file() -> PathBuf {
    // 테스트용: OMMV_DATA_DIR 가 있으면 그 폴더에 둔다 (사용 중인 설정을 건드리지 않으려고)
    if let Some(dir) = std::env::var_os("OMMV_DATA_DIR") {
        return PathBuf::from(dir).join("prefs.json");
    }
    let base = std::env::var_os("APPDATA")
        .map(PathBuf::from)
        .unwrap_or_else(std::env::temp_dir);
    base.join("OMMV").join("prefs.json")
}

pub fn load() -> Prefs {
    fs::read_to_string(file())
        .ok()
        .and_then(|s| serde_json::from_str(&s).ok())
        .unwrap_or_default()
}

pub fn save(prefs: &Prefs) {
    let path = file();
    if let Some(dir) = path.parent() {
        let _ = fs::create_dir_all(dir);
    }
    if let Ok(json) = serde_json::to_string_pretty(prefs) {
        let _ = fs::write(path, json);
    }
}
