import std;
import integration_discord from "..";

fn main() {
    // 01: valid Discord post at exact 2000-char boundary
    let r = integration_discord::post_channel("123456789012345678", 2000, 5, 1200);
    assert(r.ok && r.remaining_bucket == 4 && r.retry_after_ms == 0);

    // 02: diagnostics for bucket exhausted, >2000 chars, non-numeric snowflake
    let e1 = integration_discord::post_channel("123456789012345678", 50, 0, 1500);
    assert(!e1.ok && e1.rc == 3 && e1.retry_after_ms == 1500 && integration_discord::discord_diagnostic(e1.rc) == "discord_bucket_rate_limited");
    let e2 = integration_discord::post_channel("123456789012345678", 2001, 5, 100);
    assert(!e2.ok && e2.rc == 2 && integration_discord::discord_diagnostic(e2.rc) == "content_length_out_of_bounds");
    let e3 = integration_discord::post_channel("ch_abc", 10, 5, 100);
    assert(!e3.ok && e3.rc == 1 && integration_discord::discord_diagnostic(e3.rc) == "invalid_snowflake_channel_id");

    // 03: last bucket token succeeds leaving 0
    let r2 = integration_discord::post_channel("123456", 1, 1, 500);
    assert(r2.ok && r2.remaining_bucket == 0);
    // diagnostic coverage
    assert(integration_discord::discord_diagnostic(0) == "ok");
    assert(integration_discord::discord_diagnostic(1) == "invalid_snowflake_channel_id");
    assert(integration_discord::discord_diagnostic(2) == "content_length_out_of_bounds");
    assert(integration_discord::discord_diagnostic(3) == "discord_bucket_rate_limited");
    assert(integration_discord::discord_diagnostic(99) == "unknown_discord_error");
    assert(integration_discord::discord_diagnostic(-1) == "unknown_discord_error");
    print("E2E OK");
}
