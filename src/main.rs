//! OMMV 실행 파일 (Windows 전용).

#![cfg_attr(windows, windows_subsystem = "windows")]

#[cfg(not(windows))]
compile_error!("OMMV 는 Windows 전용이에요.");

use nsh_platform_windows::{AppOptions, AppSource, Root, run_app};

fn main() -> std::process::ExitCode {
    env_logger::init();
    ommv::claim_single_instance();
    run_app(
        AppSource::Rust(Root::of::<ommv::App>().tokens(ommv::theme_tokens())),
        AppOptions {
            title: ommv::APP_NAME.to_owned(),
            app_id: ommv::APP_ID.to_owned(),
            size: (1100, 800),
            ..Default::default()
        },
    )
}
