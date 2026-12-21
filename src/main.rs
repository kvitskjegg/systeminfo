use slint::{ModelRc, VecModel};
use std::{cell::RefCell, collections::HashMap, rc::Rc, process::Command};
slint::include_modules!();
type Data = HashMap<String, String>;
const SYSTEM: &[(&str,&str)] = &[("Machine","machine"),("User","user"),("Kernel","kernel"),("Uptime","uptime"),("Installed packages","packages"),("Shell","shell"),("Desktop","desktop"),("Display server","session"),("Resolution","resolution"),("Processor","cpu")];
const GPU1: &[(&str,&str)] = &[("Device","gpu1"),("Kernel driver","gpu1_driver")];
const GPU2: &[(&str,&str)] = &[("Device","gpu2"),("Kernel driver","gpu2_driver")];
const GRAPHICS: &[(&str,&str)] = &[("OpenGL renderer","renderer"),("OpenGL version","opengl"),("OpenGL Core","core"),("OpenGL ES","es"),("Vulkan instance","vulkan")];
const OTHER: &[(&str,&str)] = &[("Swap","swap"),("Filesystem","filesystem"),("Available /","disk_available"),("Interface","interface"),("Local IP","ip")];
fn get<'a>(d: &'a Data, key: &str) -> &'a str { d.get(key).map(String::as_str).unwrap_or("N/A") }
fn units(s: &str) -> String {
    s.split_whitespace().map(|part| {
        for (suffix, unit) in [("Ki", "KiB"), ("Mi", "MiB"), ("Gi", "GiB"), ("Ti", "TiB"), ("K", "KiB"), ("M", "MiB"), ("G", "GiB"), ("T", "TiB"), ("B", "B")] {
            if let Some(n) = part.strip_suffix(suffix) { if n.parse::<f64>().is_ok() { return format!("{n} {unit}"); } }
        }
        part.to_owned()
    }).collect::<Vec<_>>().join(" ")
}
fn in_flatpak() -> bool {
    std::path::Path::new("/.flatpak-info").is_file()
}

fn host_command(program: &str) -> Command {
    let mut cmd = if in_flatpak() {
        let mut spawn = Command::new("flatpak-spawn");
        spawn.args(["--host", "--watch-bus", "--env=LC_ALL=C.UTF-8", program]);
        spawn
    } else {
        Command::new(program)
    };
    cmd.env("LC_ALL", "C.UTF-8");
    cmd
}

fn distro_logo() -> Option<slint::Image> {
    let os = String::from_utf8(host_command("cat").arg("/etc/os-release").output().ok()?.stdout).ok()?;
    let logo = os.lines().find_map(|l| l.strip_prefix("LOGO=")).unwrap_or("").trim_matches('"');
    let mut names = Vec::new();
    if !logo.is_empty() && logo.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'-' || b == b'_') { names.push(logo); }
    if os.to_ascii_lowercase().contains("opensuse") { names.extend(["openSUSE-distributor-logo", "distributor-logo-openSUSE", "distributor-logo-opensuse"]); }
    let prefix = if in_flatpak() { "/run/host" } else { "" };
    for name in names {
        for dir in [
            "/usr/share/icons/hicolor/scalable/apps",
            "/usr/share/icons/hicolor/256x256/apps",
            "/usr/share/icons/hicolor/128x128/apps",
            "/usr/share/icons/hicolor/96x96/apps",
            "/usr/share/icons/hicolor/64x64/apps",
            "/usr/share/icons/hicolor/48x48/apps",
            "/usr/share/pixmaps",
            "/usr/share/icons",
        ] {
            for ext in ["svg", "png"] {
                let path = std::path::PathBuf::from(format!("{prefix}{dir}/{name}.{ext}"));
                if !path.is_file() { continue; }
                if let Ok(img) = slint::Image::load_from_path(&path) {
                    return Some(img);
                }
            }
        }
    }
    None
}
fn fraction(d: &Data, key: &str) -> f32 { get(d,key).trim_end_matches('%').replace(',',".").parse::<f32>().map(|v| (v/100.0).clamp(0.0,1.0)).unwrap_or(-1.0) }
fn rows(d: &Data, fields: &[(&str,&str)]) -> ModelRc<Detail> { ModelRc::from(Rc::new(VecModel::from(fields.iter().map(|(label,key)| Detail { label: (*label).into(), value: if *key == "swap" || *key == "disk_available" { units(get(d,key)).into() } else { get(d,key).into() } }).collect::<Vec<_>>())) ) }
fn collect(live: bool, gpu: bool) -> Result<Data,String> {
    let output = host_command("bash").args(["-c",if live { include_str!("live.sh") } else { include_str!("collect.sh") }]).env("LC_ALL","C.UTF-8").output().map_err(|e| e.to_string())?;
    if !output.status.success() { return Err(String::from_utf8_lossy(&output.stderr).trim().to_owned()); }
    let mut d: Data = String::from_utf8_lossy(&output.stdout).lines().filter_map(|line| line.split_once('\t')).map(|(k,v)| (k.to_owned(),v.to_owned())).collect();
    if !d.contains_key(if live { "memory" } else { "os" }) { return Err("No system information received".into()); }
    if gpu {
        let result = host_command("timeout").args(["4s", "nvidia-smi", "--query-gpu=name,driver_version,temperature.gpu,memory.used,memory.total,utilization.gpu,clocks.gr,power.draw", "--format=csv,noheader,nounits"]).output();
        if let Ok(out) = result { if out.status.success() {
            let text = String::from_utf8_lossy(&out.stdout);
            if let Some(line) = text.lines().next() {
                let v: Vec<_> = line.split(',').map(str::trim).collect();
                if v.len() == 8 {
                    for (key, value) in [("nv_name",v[0].to_owned()),("nv_driver",v[1].to_owned()),("nv_temp",v[2].to_owned()),("nv_used",v[3].to_owned()),("nv_total",v[4].to_owned()),("nv_load",format!("{} %",v[5])),("nv_clock",format!("{} MHz",v[6])),("nv_power",format!("{} W",v[7]))] { d.insert(key.into(),value); }
                }
            }
        } }
    }
    Ok(d)
}
fn apply(ui: &MainWindow, d: &Data) -> String {
    ui.set_os(get(d,"os").into()); ui.set_subtitle(format!("{} · {} · {}",get(d,"machine"),get(d,"desktop"),get(d,"session")).into());
    let temp = get(d,"temperature").trim().trim_end_matches("°C").trim().trim_start_matches('+').parse::<f32>().ok();
    ui.set_temperature(temp.map(|v| format!("{v:.1} °C")).unwrap_or_else(|| "N/A".into()).into());
    ui.set_temperature_c(get(d,"temperature").trim().trim_end_matches("°C").trim_start_matches('+').parse::<f32>().unwrap_or(-1.0)); ui.set_memory(units(get(d,"memory")).into()); ui.set_disk(units(get(d,"disk")).into()); ui.set_battery(get(d,"battery").into());
    ui.set_memory_fraction(fraction(d,"memory_percent")); ui.set_disk_fraction(fraction(d,"disk_percent")); ui.set_battery_fraction(fraction(d,"battery"));
    ui.set_system_rows(rows(d,SYSTEM)); ui.set_graphics_rows(rows(d,GRAPHICS)); ui.set_gpu1_rows(rows(d,GPU1)); ui.set_gpu2_rows(rows(d,GPU2)); ui.set_has_gpu2(get(d,"gpu2") != "N/A"); ui.set_other_rows(rows(d,OTHER));
    let monitored = ui.get_gpu_monitor();
    let nv_temp = get(d,"nv_temp").parse::<f32>().unwrap_or(-1.0);
    let used = get(d,"nv_used").parse::<f32>().ok();
    let total = get(d,"nv_total").parse::<f32>().ok();
    ui.set_nv_available(monitored && d.contains_key("nv_name"));
    ui.set_nv_temp(if monitored { nv_temp } else { -1.0 });
    ui.set_nv_vram(match (used,total) { (Some(u),Some(t)) => format!("{u:.0} / {t:.0} MiB").into(), _ => "N/A".into() });
    ui.set_nv_fraction(match (used,total) { (Some(u),Some(t)) if t > 0.0 => (u/t).clamp(0.0,1.0), _ => -1.0 });
    ui.set_nv_rows(rows(d,&[("Device","nv_name"),("Driver version","nv_driver"),("Clock","nv_clock"),("Power","nv_power"),("GPU utilization","nv_load")]));
    let mut report = format!("SYSTEM INFORMATION\nOperating system: {}\n",get(d,"os"));
    for (label,key) in SYSTEM.iter().chain(GPU1).chain(GPU2).chain(GRAPHICS).chain(OTHER).chain([("CPU temperature","temperature"),("Memory","memory"),("Memory usage %","memory_percent"),("Storage /","disk"),("Disk usage %","disk_percent"),("Battery","battery")].iter()) { report.push_str(&format!("{label}: {}\n",get(d,key))); }
    if monitored && d.contains_key("nv_name") { for (label,key) in [("NVIDIA device","nv_name"),("NVIDIA driver","nv_driver"),("GPU temperature C","nv_temp"),("VRAM used MiB","nv_used"),("VRAM total MiB","nv_total"),("GPU utilization","nv_load"),("GPU clock","nv_clock"),("GPU power","nv_power")] { report.push_str(&format!("{label}: {}\n",get(d,key))); } }
    report
}
fn refresh(ui: &MainWindow, report: Rc<RefCell<String>>, data: Rc<RefCell<Data>>, live: bool) {
    if ui.get_busy() { return; }
    ui.set_busy(true); if !live { ui.set_status("Collecting system information…".into()); }
    let weak = ui.as_weak();
    let gpu = ui.get_gpu_monitor();
    // Keep the non-Send report on the UI thread; transfer only the collected data.
    let (tx,rx) = std::sync::mpsc::channel();
    std::thread::spawn(move || { let _ = tx.send(collect(live,gpu)); });
    let timer = Rc::new(slint::Timer::default());
    let stop = timer.clone();
    timer.start(slint::TimerMode::Repeated,std::time::Duration::from_millis(100),move || {
        match rx.try_recv() {
            Err(std::sync::mpsc::TryRecvError::Empty) => {},
            result => {
                stop.stop();
                if let Some(ui) = weak.upgrade() {
                    ui.set_busy(false);
                    match result {
                        Ok(Ok(d)) => { if live { data.borrow_mut().retain(|k,_| !k.starts_with("nv_")); data.borrow_mut().extend(d); } else { *data.borrow_mut() = d; } *report.borrow_mut() = apply(&ui,&data.borrow()); if !live { ui.set_status("System information loaded".into()); } },
                        Ok(Err(e)) => ui.set_status(format!("Collection failed: {e}").into()),
                        _ => ui.set_status("Collector stopped unexpectedly".into()),
                    }
                }
            }
        }
    });
}
fn config_path() -> Option<std::path::PathBuf> {
    std::env::var_os("XDG_CONFIG_HOME").map(std::path::PathBuf::from).or_else(|| std::env::var_os("HOME").map(|h| std::path::PathBuf::from(h).join(".config"))).map(|p| p.join("systeminfo/settings.conf"))
}
fn save_settings(ui: &MainWindow) {
    if let Some(p) = config_path() { if let Some(dir) = p.parent() { let _ = std::fs::create_dir_all(dir); } let size = ui.window().size(); let _ = std::fs::write(p,format!("theme={}\nauto={}\nwidth={}\nheight={}\n",ui.get_theme_index(),ui.get_auto_refresh(),size.width,size.height)); }
}
fn main() -> Result<(),slint::PlatformError> {
    let ui = MainWindow::new()?;
    if let Some(logo) = distro_logo() { ui.set_distro_logo(logo); }
    if let Some(p) = config_path() { if let Ok(c) = std::fs::read_to_string(p) {
        let mut width = 0; let mut height = 0;
        for (k,v) in c.lines().filter_map(|l| l.split_once('=')) { match k { "theme" => ui.set_theme_index(v.parse::<i32>().unwrap_or(0).clamp(0,3)), "auto" => ui.set_auto_refresh(v == "true"), "width" => width = v.parse::<u32>().unwrap_or(0), "height" => height = v.parse::<u32>().unwrap_or(0), _ => {} } }
        if width >= 680 && height >= 500 && width <= 7680 && height <= 4320 { ui.window().set_size(slint::PhysicalSize::new(width,height)); }
    } }
    let report = Rc::new(RefCell::new(String::new()));
    let data = Rc::new(RefCell::new(Data::new()));
    { let weak = ui.as_weak(); let report = report.clone(); let data = data.clone(); ui.on_refresh(move || { if let Some(ui) = weak.upgrade() { refresh(&ui,report.clone(),data.clone(),false); } }); }
    { let weak = ui.as_weak(); let report = report.clone(); ui.on_copy_report(move || { if let Some(ui) = weak.upgrade() { if report.borrow().is_empty() { ui.set_status("No report available".into()); return; } ui.invoke_copy_to_clipboard(report.borrow().as_str().into()); ui.set_status("Information copied".into()); } }); }
    { let weak = ui.as_weak(); let report = report.clone(); ui.on_save_report(move || { if let Some(ui) = weak.upgrade() { if report.borrow().is_empty() { ui.set_status("No report available".into()); return; } let path = std::env::var_os(if in_flatpak() { "XDG_DATA_HOME" } else { "HOME" }).map(std::path::PathBuf::from).inspect(|p| { let _ = std::fs::create_dir_all(p); }).unwrap_or_else(|| std::path::PathBuf::from(".")).join(format!("systeminfo-{}.txt",std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).unwrap_or_default().as_nanos())); let result = std::fs::OpenOptions::new().write(true).create_new(true).open(&path).and_then(|mut f| { use std::io::Write; f.write_all(report.borrow().as_bytes()) }); ui.set_status(match result { Ok(()) => format!("Saved: {}",path.display()).into(), Err(e) => format!("Save error: {e}").into() }); } }); }
    ui.set_busy(false);
    refresh(&ui,report.clone(),data.clone(),false);
    let live_timer = slint::Timer::default();
    let weak = ui.as_weak();
    live_timer.start(slint::TimerMode::Repeated,std::time::Duration::from_secs(5),move || { if let Some(ui) = weak.upgrade() { if ui.get_auto_refresh() && !data.borrow().is_empty() { refresh(&ui,report.clone(),data.clone(),true); } } });
    let result = ui.run();
    save_settings(&ui);
    result
}
