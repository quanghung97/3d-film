import json
from pathlib import Path
import subprocess
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / 'ui-workspace-reminder.py'
ROOT = SCRIPT.parents[2]


class UiWorkspaceReminderTest(unittest.TestCase):
    def invoke(self, path):
        result = subprocess.run(
            ['python3', '-I', str(SCRIPT)],
            input=json.dumps({'tool_input': {'file_path': str(ROOT / path)}}),
            text=True,
            capture_output=True,
            check=True,
        )
        return json.loads(result.stdout) if result.stdout.strip() else None

    def test_mobile_visual_edit_reminds_even_for_small_changes(self):
        output = self.invoke('mobile/lib/presentation/nav_home/widgets/title.dart')
        context = output['hookSpecificOutput']['additionalContext']
        self.assertEqual(output['hookSpecificOutput']['hookEventName'], 'PostToolUse')
        self.assertIn('.ui-workspace/<feature-kebab-case>/app_screenshots/', context)
        self.assertIn('naming', context)

    def test_theme_and_frontend_layout_remind(self):
        for path in ['mobile/lib/core/theme/app_colors.dart', 'frontend/src/home.css']:
            with self.subTest(path=path):
                self.assertIsNotNone(self.invoke(path))

    def test_non_ui_work_does_not_remind(self):
        for path in [
            'backend/src/services/home.service.ts',
            'mobile/lib/domain/transit/entities/transit_event.dart',
            'mobile/test/presentation/home/home_test.dart',
            '.agents/rules/ui-workspace-evidence.md',
        ]:
            with self.subTest(path=path):
                self.assertIsNone(self.invoke(path))

    def test_workspace_evidence_does_not_trigger_itself(self):
        self.assertIsNone(self.invoke('.ui-workspace/home/reports/verification.md'))


if __name__ == '__main__':
    unittest.main()
