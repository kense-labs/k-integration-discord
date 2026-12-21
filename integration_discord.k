namespace integration_discord;
import std;
import .internal.integration_discord_core;

struct DiscordPost {
    ok:               bool = false,
    rc:               i64  = 0,
    remaining_bucket: i64  = 0,
    retry_after_ms:   i64  = 0,
}

inline fn discord_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_snowflake_channel_id"; }
    if rc == 2 { return "content_length_out_of_bounds"; }
    if rc == 3 { return "discord_bucket_rate_limited"; }
    return "unknown_discord_error";
}

inline fn post_channel(
    channel_id:       const u8[:],
    content_len:      i64,
    bucket_remaining: i64,
    reset_after_ms:   i64,
) -> DiscordPost {
    if !integration_discord_core::is_snowflake(channel_id) {
        return DiscordPost { ok: false, rc: 1, .. };
    }
    if content_len <= 0 || content_len > 2000 {
        return DiscordPost { ok: false, rc: 2, .. };
    }
    if bucket_remaining <= 0 {
        let w = if reset_after_ms > 0 { reset_after_ms } else { 1000 };
        return DiscordPost { ok: false, rc: 3, remaining_bucket: 0, retry_after_ms: w };
    }
    return DiscordPost { ok: true, rc: 0, remaining_bucket: bucket_remaining - 1, retry_after_ms: 0 };
}
