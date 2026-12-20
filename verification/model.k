import std;
import integration_discord from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let lens = [0, 100, 2000, 2001];
    let rems = [0, 1, 3];
    for li in 4 {
        for ri in 3 {
            let r = integration_discord::post_channel("987654321", lens[li], rems[ri], 800);
            let valid_l = lens[li] >= 1 && lens[li] <= 2000;
            let exp = valid_l && rems[ri] > 0;
            let post = if exp {
                r.rc == 0 && r.remaining_bucket == rems[ri] - 1 && r.retry_after_ms == 0
            } else if valid_l && rems[ri] == 0 {
                r.rc == 3 && r.retry_after_ms == 800
            } else {
                r.rc == 2
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
