namespace integration_discord_core;
import std;

inline fn is_snowflake(s: const u8[:]) -> bool {
    if s.len < 6 || s.len > 22 { return false; }
    for i in s.len { if s[i] < 48 || s[i] > 57 { return false; } }
    return true;
}
