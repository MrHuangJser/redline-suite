// Redline Suite i18n support (header-only C++20).
// Defaults strictly to English ("en") with zero GDI/canvas overhead when active text is pure ASCII.
// Supports built-in Simplified Chinese ("zh-CN") and straightforward addition of new locales.
#pragma once

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>

#include <algorithm>
#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <optional>
#include <string>
#include <string_view>

namespace redline_i18n {

enum class Lang : uint8_t {
    En = 0,
    ZhCn = 1,
    Count
};

enum class Group : uint8_t {
    Suite = 0,
    Exhaust = 1,
    Drivetrain = 2,
    ForcedInduction = 3,
    ExhaustHeat = 4,
    Volume = 5,
    Count
};

inline constexpr size_t kPauseRowCount = 30;

// UI string catalog for the Pause panel in src/redline_pause.hpp.
// kEn matches upstream English character-for-character.
struct Strings {
    const char* panel_title;
    const char* panel_subtitle;
    const char* modes[3];
    const char* groups[static_cast<size_t>(Group::Count)];
    const char* row_labels[kPauseRowCount];
    const char* status_on;
    const char* status_off;
    const char* status_held;
    const char* status_reset;
    const char* status_confirm;
    const char* hint_confirm_reset;
    const char* hint_redline_off;
    const char* hint_master_volume;
    const char* hint_track_volume;
    const char* hint_requires_flames;
    const char* hint_ev_intake_ready;
    const char* hint_ev_intake_need_motor;
    const char* hint_mode_share;
    const char* hint_mode_full;
    const char* hint_mode_auto;
    const char* hint_sharing_detected;
    const char* hint_sharing_manual;
    const char* hint_resume_apply;
    const char* footer_gamepad;

    constexpr const char* group(Group g) const noexcept {
        const auto idx = static_cast<size_t>(g);
        return idx < static_cast<size_t>(Group::Count) ? groups[idx] : "";
    }
};

// Pre-staged Redline 1.1.0 Pause & Ctrl+F7 quick-menu string catalog, ready to wire as soon as
// upstream 1.1.0 C++ plugin source lands in src/.
struct StringsV110 {
    const char* launch_pops;
    const char* group_drive;
    const char* group_events;
    const char* group_details;
    const char* sections[7];
    const char* style_labels[12];
    const char* drive_modes[4];
    const char* flame_colors[7];
    const char* flame_sizes[4];
    const char* engine_characters[3];
    const char* off_on[2];
    const char* ignite_pedestrians;
    const char* language_label;
    const char* language_auto;
    const char* language_name;
    const char* quick_subtitle;
    const char* hint_close_apply_live;
    const char* footer_keyboard;
};

inline constexpr Strings kEn = {
    "REDLINE SUITE",
    "VISE PLUGINS",
    {"AUTO", "SHARE", "FULL"},
    {"SUITE", "EXHAUST", "DRIVETRAIN", "FORCED INDUCTION", "EXHAUST HEAT", "VOLUME"},
    {
        "Enable Redline",
        "Launch control pops",
        "Lift-off pops and anti-lag",
        "Shift pops",
        "Rev limiter pops",
        "Exhaust burble",
        "Exhaust flames",
        "Big flames",
        "Traffic pops",
        "Downshift rev-match blips",
        "Engine running sound",
        "Engine starts",
        "Lift and shift accents",
        "Electric motors",
        "EV intake sound",
        "Turbo whistle and spool",
        "Blow-off valve",
        "Turbo flutter",
        "Supercharger whine",
        "Exhaust heat glow",
        "Hot exhaust smoke",
        "Redline volume",
        "Engine and starts",
        "Player pops",
        "Turbo spool",
        "Supercharger",
        "Blow-off and flutter",
        "Downshift blips",
        "Exhaust compatibility",
        "Restore defaults"
    },
    "ON",
    "OFF",
    "HELD",
    "RESET",
    "CONFIRM",
    "Select again to reset all settings.",
    "Redline is off. Your choices are kept.",
    "All Redline audio. Left / right adjusts. Select restores 100%.",
    "Left / right adjusts volume. Select restores 100%.",
    "Requires Exhaust flames. Pops stay independent.",
    "Optional air sound under load. Motor tones stay independent.",
    "Enable Electric motors to hear the optional intake.",
    "Share: hold Redline exhaust and turbo effects for another mod.",
    "Full: use your Redline choices even if another mod is active.",
    "Auto: share exhaust and turbo when KZIOX is detected.",
    "KZIOX detected. HELD effects stay saved.",
    "Sharing exhaust and turbo. HELD effects stay saved.",
    "Changes apply when you resume.",
    "D-pad / stick   Move       X / A   Select       Circle / B   Back"
};

inline constexpr Strings kZhCn = {
    "Redline 套件",
    "VISE 插件",
    {"自动", "共享", "完整"},
    {
        "套件",
        "排气",
        "传动与引擎",
        "强制进气",
        "排气热效",
        "音量控制"
    },
    {
        "启用 Redline",
        "弹射起步回火",
        "收油回火与偏时点火",
        "换挡回火",
        "断油回火",
        "排气低频咕噜声",
        "排气火焰",
        "大型排气火焰",
        "交通车辆回火",
        "降档补油轰油",
        "引擎运转声浪",
        "引擎启动声浪",
        "收油与换挡声浪细节",
        "电机声浪",
        "电车进气声",
        "涡轮哨音与起压",
        "泄压阀声",
        "涡轮松油颤音",
        "机械增压啸叫",
        "排气高温红热",
        "高温排气烟雾",
        "Redline 总音量",
        "引擎与启动",
        "玩家回火",
        "涡轮起压",
        "机械增压",
        "泄压与颤音",
        "降档补油",
        "排气兼容模式",
        "恢复默认设置"
    },
    "开启",
    "关闭",
    "已暂挂",
    "重置",
    "确认重置",
    "再次按下确认以重置所有设置。",
    "Redline 已关闭，各项开关设置仍会保留。",
    "控制全部 Redline 音效音量。左右键调整，确认键恢复 100%。",
    "左右键调整音量，确认键恢复 100%。",
    "需要开启“排气火焰”；回火声效保持独立运作。",
    "负载下的可选气流声，电机声浪保持独立运作。",
    "请先开启“电机声浪”以启用可选的电车进气声。",
    "共享：暂挂 Redline 排气与涡轮效果以兼容其他模组。",
    "完整：即使检测到其他排气模组，仍启用所选 Redline 效果。",
    "自动：检测到 KZIOX 或 Backfire.asi 时自动共享并暂挂排气与涡轮效果。",
    "已检测到 KZIOX 或 Backfire.asi，“已暂挂”效果的原开关状态仍会保留。",
    "正在共享排气与涡轮，“已暂挂”效果的原开关状态仍会保留。",
    "返回继续游戏时自动保存并应用更改。",
    "方向键 / 摇杆   移动       X / A   选择       Circle / B   返回"
};

inline constexpr StringsV110 kEnV110 = {
    "Launch pops (brake + gas + handbrake)",
    "DRIVE",
    "EVENTS",
    "DETAILS",
    {
        "Audio levels",
        "Engine and shifts",
        "Pops and exhaust",
        "Flames and heat",
        "Turbo and supercharger",
        "Street reactions",
        "Compatibility and reset"
    },
    {
        "Drive mode",
        "Flame color",
        "Flame size",
        "Engine character",
        "Crowd reactions",
        "Noise warnings",
        "One star after warning",
        "Rev replies",
        "Parked alarms",
        "Nitrous effects",
        "Room reflections",
        "Add-on matching"
    },
    {"Street", "Quiet", "Race", "Show"},
    {"Fitted", "Amber", "Blue", "Violet", "Red", "Green", "White"},
    {"Normal", "Small", "Medium", "Large"},
    {"Auto", "Touring", "Sport"},
    {"Off", "On"},
    "Ignite pedestrians on repeated hits",
    "Language",
    "Auto",
    "English",
    "CTRL + F7",
    "Close to apply changes. The game stays live.",
    "Arrows   Move / adjust       Enter   Select       Backspace   Close"
};

inline constexpr StringsV110 kZhCnV110 = {
    "弹射起步回火（刹车 + 油门 + 手刹）",
    "驾驶",
    "街头互动",
    "细节",
    {
        "音量控制",
        "引擎与换挡",
        "回火与排气",
        "火焰与热效",
        "涡轮与机增",
        "街头互动",
        "兼容性与重置"
    },
    {
        "驾驶模式",
        "火焰颜色",
        "火焰大小",
        "引擎风格",
        "路人反应",
        "噪音警告",
        "警告后一星通缉",
        "轰油门互动",
        "触发停放车辆警报",
        "氮气特效",
        "室内声学反射",
        "附加车辆自动匹配"
    },
    {"街道", "静音", "赛道", "展示"},
    {"随车匹配", "琥珀橙", "湛蓝", "紫罗兰", "赤红", "翠绿", "纯白"},
    {"标准", "小", "中", "大"},
    {"自动", "巡航", "运动"},
    {"关闭", "开启"},
    "连续喷火点燃行人",
    "界面语言",
    "自动",
    "简体中文",
    "CTRL + F7",
    "关闭面板即可应用更改，游戏保持实时运行。",
    "方向键   移动 / 调节       Enter   选择       Backspace   关闭"
};

constexpr const Strings& strings(Lang lang) noexcept {
    switch (lang) {
    case Lang::ZhCn: return kZhCn;
    case Lang::En:
    default:         return kEn;
    }
}

constexpr const StringsV110& strings_v110(Lang lang) noexcept {
    switch (lang) {
    case Lang::ZhCn: return kZhCnV110;
    case Lang::En:
    default:         return kEnV110;
    }
}

constexpr const char* lang_code(Lang lang) noexcept {
    switch (lang) {
    case Lang::ZhCn: return "zh-CN";
    case Lang::En:
    default:         return "en";
    }
}

constexpr bool has_non_ascii(std::string_view text) noexcept {
    for (char c : text) {
        if (static_cast<unsigned char>(c) >= 0x80u) return true;
    }
    return false;
}

inline std::string_view trim_ascii(std::string_view sv) noexcept {
    size_t a = 0;
    while (a < sv.size() && static_cast<unsigned char>(sv[a]) <= 0x20u) ++a;
    size_t b = sv.size();
    while (b > a && static_cast<unsigned char>(sv[b - 1]) <= 0x20u) --b;
    return sv.substr(a, b - a);
}

inline std::string lower_tag_copy(std::string_view raw) {
    raw = trim_ascii(raw);
    if (raw.size() >= 2 && ((raw.front() == '"' && raw.back() == '"') || (raw.front() == '\'' && raw.back() == '\''))) {
        raw = trim_ascii(raw.substr(1, raw.size() - 2));
    }
    std::string out;
    out.reserve(raw.size());
    for (char ch : raw) {
        const auto uc = static_cast<unsigned char>(ch);
        if (uc == '_') out.push_back('-');
        else if (uc >= 'A' && uc <= 'Z') out.push_back(static_cast<char>(uc + ('a' - 'A')));
        else if (uc > 0x20u && uc < 0x7Fu) out.push_back(ch);
    }
    return out;
}

// Maps a raw language tag or alias onto a built-in Lang, or std::nullopt for ""/"auto"/unknown.
inline std::optional<Lang> normalize_lang(std::string_view raw) noexcept {
    const std::string tag = lower_tag_copy(raw);
    if (tag.empty() || tag == "auto") return std::nullopt;
    if (tag == "en" || tag == "english" || tag == "american" || tag.rfind("en-", 0) == 0) {
        return Lang::En;
    }
    if (tag == "zh" || tag == "zh-cn" || tag == "zh-hans" || tag == "zh-hans-cn" ||
        tag == "zh-sg" || tag == "chs" || tag == "cn" || tag == "chinese" || tag == "chinesesimp") {
        return Lang::ZhCn;
    }
    return std::nullopt;
}

inline Lang resolve_or_en(std::string_view raw) noexcept {
    return normalize_lang(raw).value_or(Lang::En);
}

// Normalizes a language tag for host event broadcast (returns "" for empty/"auto",
// canonical "en" / "zh-CN" for built-ins, or sanitized lowercase tag for external Luau packs).
inline std::string canonicalize_host_tag(std::string_view raw) {
    if (const auto builtin = normalize_lang(raw)) {
        return lang_code(*builtin);
    }
    const std::string tag = lower_tag_copy(raw);
    if (tag.empty() || tag == "auto") return {};
    std::string safe;
    safe.reserve(std::min<size_t>(tag.size(), 16u));
    for (char ch : tag) {
        const bool ok = (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') || ch == '-';
        if (!ok) return {};
        safe.push_back(ch);
        if (safe.size() >= 16u) break;
    }
    return safe;
}

inline std::string parse_ini_language(std::string_view raw) {
    return canonicalize_host_tag(raw);
}

inline const wchar_t* const* font_candidates(Lang lang, size_t& out_count) noexcept {
    static constexpr const wchar_t* kZhCnFaces[] = {
        L"Microsoft YaHei UI", L"Microsoft YaHei", L"SimHei", L"SimSun"
    };
    static constexpr const wchar_t* kFallbackFaces[] = {
        L"Segoe UI", L"Microsoft YaHei UI", L"Arial"
    };
    if (lang == Lang::ZhCn) {
        out_count = std::size(kZhCnFaces);
        return kZhCnFaces;
    }
    out_count = std::size(kFallbackFaces);
    return kFallbackFaces;
}

inline wchar_t font_probe_glyph(Lang lang) noexcept {
    return lang == Lang::ZhCn ? L'\u5957' : L'R';
}

// Resolves <plugins_dir>\vise-menu-settings.json from Spool.ini (or module) path,
// stripping VISE's ephemeral .vise-hot staging directory case-insensitively.
inline std::wstring resolve_vise_menu_settings_path(const wchar_t* ini_path) {
    if (!ini_path || !*ini_path) return {};
    std::wstring dir(ini_path);
    const size_t slash = dir.find_last_of(L"\\/");
    if (slash == std::wstring::npos) {
        return L"vise-menu-settings.json";
    }
    dir.resize(slash);
    const size_t parent_slash = dir.find_last_of(L"\\/");
    const std::wstring leaf = (parent_slash == std::wstring::npos) ? dir : dir.substr(parent_slash + 1);
    if (_wcsicmp(leaf.c_str(), L".vise-hot") == 0) {
        if (parent_slash == std::wstring::npos) dir.clear();
        else dir.resize(parent_slash);
    }
    if (!dir.empty() && dir.back() != L'\\' && dir.back() != L'/') {
        dir += L'\\';
    }
    dir += L"vise-menu-settings.json";
    return dir;
}

// Extracts the "language" string field from vise-menu-settings.json content without external deps.
inline std::string extract_vise_json_language(std::string_view json) {
    if (json.size() >= 3 &&
        static_cast<unsigned char>(json[0]) == 0xEFu &&
        static_cast<unsigned char>(json[1]) == 0xBBu &&
        static_cast<unsigned char>(json[2]) == 0xBFu) {
        json.remove_prefix(3);
    }
    size_t search_from = 0;
    while (search_from < json.size()) {
        const size_t key_pos = json.find("\"language\"", search_from);
        if (key_pos == std::string_view::npos) break;
        size_t pos = key_pos + 10;
        while (pos < json.size() && static_cast<unsigned char>(json[pos]) <= 0x20u) ++pos;
        if (pos >= json.size() || json[pos] != ':') {
            search_from = key_pos + 10;
            continue;
        }
        ++pos;
        while (pos < json.size() && static_cast<unsigned char>(json[pos]) <= 0x20u) ++pos;
        if (pos >= json.size() || json[pos] != '"') {
            search_from = pos;
            continue;
        }
        const size_t val_start = pos + 1;
        size_t val_end = val_start;
        while (val_end < json.size()) {
            if (json[val_end] == '\\') {
                val_end += 2;
                continue;
            }
            if (json[val_end] == '"') break;
            ++val_end;
        }
        if (val_end < json.size() && json[val_end] == '"') {
            return canonicalize_host_tag(json.substr(val_start, val_end - val_start));
        }
        break;
    }
    return {};
}

// Stateless helper: reads sibling plugins\vise-menu-settings.json (<= 64 KiB) and returns
// canonical language code (e.g. "en", "zh-CN"), or "" when absent / unreadable / "auto".
inline std::string detect_vise_menu_language(const wchar_t* ini_path) {
    const std::wstring settings_path = resolve_vise_menu_settings_path(ini_path);
    if (settings_path.empty()) return {};
    HANDLE h = CreateFileW(
        settings_path.c_str(), GENERIC_READ,
        FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
        nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (h == INVALID_HANDLE_VALUE) return {};

    LARGE_INTEGER file_size{};
    if (!GetFileSizeEx(h, &file_size) || file_size.QuadPart <= 0 || file_size.QuadPart > 65536) {
        CloseHandle(h);
        return {};
    }
    std::string buf(static_cast<size_t>(file_size.QuadPart), '\0');
    DWORD got = 0;
    const BOOL ok = ReadFile(h, buf.data(), static_cast<DWORD>(buf.size()), &got, nullptr);
    CloseHandle(h);
    if (!ok || got == 0) return {};
    buf.resize(got);
    return extract_vise_json_language(buf);
}

// Thread-safe runtime language coordinator shared between Spool's 1s worker, script tick, and Pause HUD.
namespace detail {

inline constexpr uint8_t kUnsetLang = 0xFFu;
inline std::atomic<uint8_t> g_panel_lang{kUnsetLang};
inline std::atomic<uint8_t> g_host_lang{kUnsetLang};
inline std::atomic<bool> g_broadcast_pending{false};
inline SRWLOCK g_host_lock = SRWLOCK_INIT;
inline std::string g_ini_override;
inline std::string g_vise_detected;
inline std::string g_effective_host_tag;
inline FILETIME g_vise_seen_mtime{};
inline bool g_vise_had_file = false;

inline void recompute_host_locked() {
    const std::string& next = !g_ini_override.empty() ? g_ini_override : g_vise_detected;
    if (const auto parsed = normalize_lang(next)) {
        g_host_lang.store(static_cast<uint8_t>(*parsed), std::memory_order_release);
    } else {
        g_host_lang.store(kUnsetLang, std::memory_order_release);
    }
    if (next != g_effective_host_tag) {
        g_effective_host_tag = next;
        g_broadcast_pending.store(true, std::memory_order_release);
    }
}

inline void refresh_vise_file_locked(const wchar_t* ini_path, bool force_read) {
    const std::wstring settings_path = resolve_vise_menu_settings_path(ini_path);
    if (settings_path.empty()) return;
    WIN32_FILE_ATTRIBUTE_DATA attr{};
    if (!GetFileAttributesExW(settings_path.c_str(), GetFileExInfoStandard, &attr)) {
        if (g_vise_had_file || force_read) {
            g_vise_had_file = false;
            g_vise_seen_mtime = {};
            g_vise_detected.clear();
        }
        return;
    }
    if (!force_read && g_vise_had_file && CompareFileTime(&attr.ftLastWriteTime, &g_vise_seen_mtime) == 0) {
        return;
    }
    g_vise_had_file = true;
    g_vise_seen_mtime = attr.ftLastWriteTime;
    g_vise_detected = detect_vise_menu_language(ini_path);
}

} // namespace detail

inline Lang active_lang() noexcept {
    const uint8_t panel = detail::g_panel_lang.load(std::memory_order_acquire);
    if (panel < static_cast<uint8_t>(Lang::Count)) {
        return static_cast<Lang>(panel);
    }
    const uint8_t host = detail::g_host_lang.load(std::memory_order_acquire);
    if (host < static_cast<uint8_t>(Lang::Count)) {
        return static_cast<Lang>(host);
    }
    return Lang::En;
}

inline void set_panel_lang(std::string_view code) noexcept {
    const std::string tag = lower_tag_copy(code);
    if (tag.empty() || tag == "auto") {
        detail::g_panel_lang.store(detail::kUnsetLang, std::memory_order_release);
        return;
    }
    detail::g_panel_lang.store(static_cast<uint8_t>(resolve_or_en(tag)), std::memory_order_release);
}

inline void clear_panel_lang() noexcept {
    detail::g_panel_lang.store(detail::kUnsetLang, std::memory_order_release);
}

inline void poll_host_sources(const wchar_t* ini_path, std::string_view ini_override, bool force_read = false) {
    const std::string clean_ini = canonicalize_host_tag(ini_override);
    AcquireSRWLockExclusive(&detail::g_host_lock);
    detail::g_ini_override = clean_ini;
    detail::refresh_vise_file_locked(ini_path, force_read);
    detail::recompute_host_locked();
    ReleaseSRWLockExclusive(&detail::g_host_lock);
}

inline void poll_vise_menu_only(const wchar_t* ini_path) {
    AcquireSRWLockExclusive(&detail::g_host_lock);
    detail::refresh_vise_file_locked(ini_path, false);
    detail::recompute_host_locked();
    ReleaseSRWLockExclusive(&detail::g_host_lock);
}

inline void request_host_broadcast() noexcept {
    AcquireSRWLockShared(&detail::g_host_lock);
    const bool has_tag = !detail::g_effective_host_tag.empty();
    ReleaseSRWLockShared(&detail::g_host_lock);
    if (has_tag) {
        detail::g_broadcast_pending.store(true, std::memory_order_release);
    }
}

inline bool take_host_broadcast_json(char* out_json, size_t cap) noexcept {
    if (!out_json || cap < 4u || !detail::g_broadcast_pending.exchange(false, std::memory_order_acq_rel)) {
        return false;
    }
    AcquireSRWLockShared(&detail::g_host_lock);
    const std::string tag = detail::g_effective_host_tag;
    ReleaseSRWLockShared(&detail::g_host_lock);
    const int n = std::snprintf(out_json, cap, "\"%s\"", tag.c_str());
    return n >= 2 && static_cast<size_t>(n) < cap;
}

} // namespace redline_i18n
