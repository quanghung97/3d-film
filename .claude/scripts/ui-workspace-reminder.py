#!/usr/bin/env python3
import json
from pathlib import Path
import sys


ROOT = Path(__file__).resolve().parents[2]


def main():
    payload = json.load(sys.stdin)
    raw_path = payload.get('tool_input', {}).get('file_path')
    if not raw_path:
        return
    path = Path(raw_path)
    if not path.is_absolute():
        path = ROOT / path
    try:
        relative = path.resolve().relative_to(ROOT).as_posix()
    except ValueError:
        return

    mobile_ui = relative.startswith((
        'mobile/lib/presentation/',
        'mobile/lib/common/widgets/',
        'mobile/lib/common/scaffold/',
        'mobile/lib/core/theme/',
        'mobile/lib/core/design_system/',
        'mobile/assets/',
    ))
    frontend_ui = relative.startswith('frontend/src/') and path.suffix in {
        '.tsx', '.jsx', '.vue', '.svelte', '.html', '.css', '.scss', '.sass', '.less',
    }
    if not (mobile_ui or frontend_ui):
        return

    print(json.dumps({
        'hookSpecificOutput': {
            'hookEventName': 'PostToolUse',
            'additionalContext': (
                'If this edit adds/changes rendered UI or layout, before completion '
                'save and inspect screenshots in '
                f'{ROOT}/.ui-workspace/<feature-kebab-case>/app_screenshots/. '
                'Follow .agents/rules/ui-workspace-evidence.md for descriptive naming '
                '(component--state--device--locale--mode--timestamp), a verification '
                'note in reports/, and the workspace path in the handoff. '
                'Even small visual edits need evidence. Non-visual logic-only edits '
                'are exempt; unavailable/obscured captures must be reported as blocked, '
                'not verified. This reminder does not capture or upload files for you.'
            ),
        },
    }))


if __name__ == '__main__':
    main()
