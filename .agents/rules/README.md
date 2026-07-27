# Rules

Quy tắc luôn-bật (always-on) cho Claude, theo pattern "canonical → generated mirror"
giống `.agents/skills/`.

## Cách hoạt động

- Mỗi file `*.md` trong thư mục này là **một quy tắc**. Đây là nguồn canonical — viết và sửa ở đây.
- Script `.claude/scripts/sync-rules.sh` mirror toàn bộ `.agents/rules/` → `.claude/rules/`
  (trừ `README.md`), giống cách `sync-skills.sh` mirror skills.
- Claude Code **tự động khám phá** `.claude/rules/*.md` (cơ chế native, không cần `@import`):
  rule không có `paths:` được nạp vào context mỗi session; rule có `paths:` chỉ nạp khi
  Claude làm việc với file khớp glob.
- Script chạy tự động qua SessionStart hook (xem `.claude/settings.json`), hoặc chạy tay:
  ```
  bash .claude/scripts/sync-rules.sh
  ```

## Quy ước

- **KHÔNG sửa** `.claude/rules/` bằng tay — nó là mirror sinh ra, sẽ bị ghi đè (và bị gitignore).
- Mỗi file một quy tắc, ngắn gọn, đặt tên mô tả (`commit-and-push.md`, `testing.md`...).
- Rule khác skill: rule là chỉ dẫn luôn-bật/scope theo path, ngắn; skill là quy trình nạp theo nhu cầu.

## Scope theo path (tùy chọn)

Thêm YAML frontmatter `paths:` để rule chỉ áp dụng cho file khớp glob — tiết kiệm context:

```markdown
---
paths:
  - "src/api/**/*.ts"
---

# API rules
- Mọi endpoint phải validate input...
```

Rule không có `paths:` áp dụng cho mọi file, nạp ngay từ đầu session.

## Subrepo

Subrepo (backend/frontend/mobile/...) có thể có `.agents/rules/` riêng; script tự mirror sang
`.claude/rules/` của subrepo đó. Claude tự khám phá nested `.claude/rules/` khi làm việc trong
subrepo — không cần wiring thêm.
